import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../../core/params/params.dart';

abstract class PagedReportEvent extends Equatable {
  const PagedReportEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadReportEvent extends PagedReportEvent {
  /// `true`: بيفضّي التقرير (أول فتح أو إعادة المحاولة). `false`: البيانات
  /// الحالية بتفضل ظاهرة (السحب للتحديث أو تغيير من شاشة تانية).
  final bool reset;

  const LoadReportEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

class LoadMoreReportEvent extends PagedReportEvent {
  const LoadMoreReportEvent();
}

/// فلتر جديد — التقرير بيتحمّل من الأول.
class ChangeReportFilterEvent<F> extends PagedReportEvent {
  final F filter;

  const ChangeReportFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

typedef BaseReportState<R> = BaseState<R>;

/// الأساس لكشوف الحساب (المساهم، الشركة، التصنيف) ومعاينة التوزيع: تقرير
/// [R] فيه إجماليات وحركاته صفحات، وفلتر [F].
///
/// - `data`: التقرير، والحركات متجمّعة من كل الصفحات اللي اتحمّلت.
/// - `metadata['filter']`: الفلتر الحالي (للـ `buildWhen`).
abstract class PagedReportBloc<R, F>
    extends Bloc<PagedReportEvent, BaseState<R>> {
  PagedReportBloc({
    required F initialFilter,
    Stream<Object?>? refreshOn,
    this.pageSize = 20,
    Duration? filterDebounce,
  }) : _filter = initialFilter,
       super(BaseState<R>(metadata: {'filter': initialFilter})) {
    on<LoadReportEvent>(_onLoad, transformer: restartable());
    on<LoadMoreReportEvent>(_onLoadMore, transformer: droppable());
    on<ChangeReportFilterEvent<F>>(
      _onFilter,
      transformer: filterDebounce == null
          ? restartable()
          : debounce(filterDebounce),
    );
    _refreshSub = refreshOn?.listen(
      (_) => add(const LoadReportEvent(reset: false)),
    );
  }

  final int pageSize;
  StreamSubscription<Object?>? _refreshSub;
  F _filter;

  /// بيزيد مع كل إعادة تحميل، عشان رد قديم ميكتبش فوق الجديد.
  int _generation = 0;

  F get filter => _filter;

  /// الطلب الفعلي لصفحة.
  Future<Either<Failure, R>> fetch(PageParams page, F filter);

  /// صفحة الحركات جوه التقرير.
  PaginatedResponse<Object?> pageOf(R report);

  /// بيضيف حركات [next] على [current] (الإجماليات من [current]).
  R append(R current, R next);

  bool get hasMore {
    final data = state.data;
    return data != null && pageOf(data).hasMore;
  }

  /// التقرير كله بكل صفحاته بالفلتر الحالي — لمشاركة الـ PDF.
  Future<Either<Failure, R>> fetchAll({int pageSize = 50}) async {
    var page = PageParams(pageSize: pageSize);
    R? merged;
    while (true) {
      final result = await fetch(page, _filter);
      final failure = result.fold((f) => f, (_) => null);
      if (failure != null) return Left(failure);

      final next = result.fold((_) => null, (r) => r) as R;
      merged = merged == null ? next : append(merged, next);
      final current = pageOf(next);
      // حد أقصى 100 صفحة احتياطي لو السيرفر رجّع `totalPages` غلط.
      if (!current.hasMore || current.isEmpty || page.pageIndex >= 100) {
        return Right(merged as R);
      }
      page = page.next;
    }
  }

  Future<void> _onFilter(
    ChangeReportFilterEvent<F> event,
    Emitter<BaseState<R>> emit,
  ) async {
    if (event.filter == _filter) return;
    _filter = event.filter;
    await _reload(emit, reset: true);
  }

  Future<void> _onLoad(LoadReportEvent event, Emitter<BaseState<R>> emit) =>
      _reload(emit, reset: event.reset);

  Future<void> _reload(
    Emitter<BaseState<R>> emit, {
    required bool reset,
  }) async {
    final generation = ++_generation;
    emit(
      reset
          ? BaseState<R>(status: Status.loading, metadata: {'filter': _filter})
          : state.copyWith(status: Status.loading),
    );

    final result = await fetch(PageParams(pageSize: pageSize), _filter);
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (report) => emit(
        BaseState<R>(
          status: Status.success,
          data: report,
          metadata: {'filter': _filter},
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreReportEvent event,
    Emitter<BaseState<R>> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !pageOf(current).hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final page = pageOf(current);
    final result = await fetch(
      PageParams(pageIndex: page.pageIndex + 1, pageSize: pageSize),
      _filter,
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.isLoadingMoreFailure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (next) => emit(
        state.copyWith(
          status: Status.success,
          data: append(state.data ?? current, next),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _refreshSub?.cancel();
    return super.close();
  }
}
