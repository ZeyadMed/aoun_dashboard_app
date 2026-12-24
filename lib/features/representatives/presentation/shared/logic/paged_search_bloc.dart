import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../../core/params/params.dart';

/// `abstract` مش `sealed` عشان كل ليستة تقدر تضيف أحداثها في ملفها.
abstract class PagedSearchEvent extends Equatable {
  const PagedSearchEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadPageEvent extends PagedSearchEvent {
  /// `true`: بتفضّي الليستة (أول فتح أو إعادة المحاولة).
  /// `false`: البيانات الحالية بتفضل ظاهرة (السحب للتحديث أو تغيير من شاشة تانية).
  final bool reset;

  const LoadPageEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

class LoadMorePageEvent extends PagedSearchEvent {
  const LoadMorePageEvent();
}

/// نص البحث — عليه debounce 400ms.
class SearchPageEvent extends PagedSearchEvent {
  final String search;

  const SearchPageEvent(this.search);

  @override
  List<Object?> get props => [search];
}

typedef PagedState<T> = BaseState<PaginatedResponse<T>>;

/// الأساس لليستات المقسّمة صفحات فيها بحث في موديول المناديب (المناديب،
/// سجل صرف العمولات، طلبات المناديب).
///
/// لو [refreshOn] موجود، أي حدث عليه بيعيد تحميل الليستة من غير ما يفضّيها.
abstract class PagedSearchBloc<T> extends Bloc<PagedSearchEvent, PagedState<T>> {
  PagedSearchBloc({Stream<Object?>? refreshOn, this.pageSize = 20})
      : super(const BaseState()) {
    on<LoadPageEvent>(_onLoad, transformer: restartable());
    on<LoadMorePageEvent>(_onLoadMore, transformer: droppable());
    on<SearchPageEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
    _refreshSub = refreshOn?.listen((_) => add(const LoadPageEvent(reset: false)));
  }

  final int pageSize;
  StreamSubscription<Object?>? _refreshSub;

  String _search = '';

  /// بيزيد مع كل إعادة تحميل، عشان رد قديم (بحث قديم أو صفحة إضافية)
  /// ميكتبش فوق الليستة الجديدة.
  int _generation = 0;

  String get search => _search;

  bool get hasMore => state.data?.hasMore ?? false;

  /// الطلب الفعلي لصفحة.
  Future<Either<Failure, PaginatedResponse<T>>> fetch(
    PageParams page,
    String search,
  );

  /// مفتاح العنصر لشيل المكرر بين الصفحات.
  Object? keyOf(T item);

  Future<void> _onSearch(
    SearchPageEvent event,
    Emitter<PagedState<T>> emit,
  ) async {
    final search = event.search.trim();
    if (search == _search) return;
    _search = search;
    await _reload(emit, reset: true);
  }

  Future<void> _onLoad(LoadPageEvent event, Emitter<PagedState<T>> emit) =>
      _reload(emit, reset: event.reset);

  Future<void> _reload(
    Emitter<PagedState<T>> emit, {
    required bool reset,
  }) async {
    final generation = ++_generation;
    emit(
      reset
          ? BaseState<PaginatedResponse<T>>(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await fetch(PageParams(pageSize: pageSize), _search);
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        BaseState<PaginatedResponse<T>>(status: Status.success, data: page),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMorePageEvent event,
    Emitter<PagedState<T>> emit,
  ) async {
    final current = state.data;
    if (current == null || !current.hasMore || state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final result = await fetch(
      PageParams(pageIndex: current.pageIndex + 1, pageSize: pageSize),
      _search,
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
      (page) => emit(
        state.copyWith(
          status: Status.success,
          data: (state.data ?? current).appended(page, keyOf: keyOf),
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
