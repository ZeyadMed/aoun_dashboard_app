import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/finance_data_source.dart';
import '../../../../../models/finance_entry_model.dart';
import '../../../../../models/treasury_change.dart';
import 'finance_list_event.dart';

export 'finance_list_event.dart';

typedef FinanceListState = BaseState<FinanceEntriesPage>;

/// ليستة المصروفات أو الإيرادات (حسب [InitFinanceListEvent]) بالإجمالي
/// والفلاتر والصفحات.
///
/// - `data.total`: إجمالي الكل (مش بيتأثر بالفلاتر).
/// - `metadata['filter']`: الفلاتر الحالية ([FinanceFilter]).
///
/// بيتحدّث لوحده لما مصروف/إيراد من نفس النوع (أو خزنة) يتغيّر.
class FinanceListBloc extends Bloc<FinanceListEvent, FinanceListState> {
  final FinanceDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;

  FinanceListBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(const BaseState()) {
    on<InitFinanceListEvent>(_onInit, transformer: restartable());
    on<LoadFinanceListEvent>(_onLoad, transformer: restartable());
    on<ChangeFinanceFilterEvent>(_onFilter, transformer: restartable());
    on<LoadMoreFinanceListEvent>(_onLoadMore, transformer: droppable());
    _changesSub = changes.changes.listen(_onChange);
  }

  static const int pageSize = 20;

  FinanceKind _kind = FinanceKind.expense;
  FinanceFilter _filter = const FinanceFilter();

  /// بيزيد مع كل إعادة تحميل، عشان رد قديم (فلتر قديم أو صفحة إضافية)
  /// ميكتبش فوق الليستة الجديدة.
  int _generation = 0;

  FinanceKind get kind => _kind;

  FinanceFilter get filter => _filter;

  bool get hasMore => state.data?.items.hasMore ?? false;

  void _onChange(TreasuryChange change) {
    if (isClosed || state.status == Status.initial) return;
    final own = _kind.isExpense
        ? TreasuryChange.expense
        : TreasuryChange.revenue;
    if (change == own || change == TreasuryChange.treasury) {
      add(const LoadFinanceListEvent(reset: false));
    }
  }

  Future<void> _onInit(
    InitFinanceListEvent event,
    Emitter<FinanceListState> emit,
  ) {
    _kind = event.kind;
    return _reload(emit, reset: true);
  }

  Future<void> _onLoad(
    LoadFinanceListEvent event,
    Emitter<FinanceListState> emit,
  ) => _reload(emit, reset: event.reset);

  Future<void> _onFilter(
    ChangeFinanceFilterEvent event,
    Emitter<FinanceListState> emit,
  ) {
    if (event.filter == _filter) return Future.value();
    _filter = event.filter;
    return _reload(emit, reset: true);
  }

  Future<void> _reload(
    Emitter<FinanceListState> emit, {
    required bool reset,
  }) async {
    final generation = ++_generation;
    final metadata = {'filter': _filter};
    emit(
      reset
          // الإجمالي مش بيتأثر بالفلاتر، فبيفضل ظاهر أثناء التحميل.
          ? BaseState<FinanceEntriesPage>(
              status: Status.loading,
              data: state.data == null
                  ? null
                  : FinanceEntriesPage(total: state.data!.total),
              metadata: metadata,
            )
          : state.copyWith(status: Status.loading, metadata: metadata),
    );

    final result = await _dataSource.getEntries(
      _kind,
      page: const PageParams(pageSize: pageSize),
      filter: _filter,
    );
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
        BaseState<FinanceEntriesPage>(
          status: Status.success,
          data: page,
          metadata: metadata,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreFinanceListEvent event,
    Emitter<FinanceListState> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.items.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final result = await _dataSource.getEntries(
      _kind,
      page: PageParams(
        pageIndex: current.items.pageIndex + 1,
        pageSize: pageSize,
      ),
      filter: _filter,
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
      (page) {
        final loaded = state.data ?? current;
        emit(
          state.copyWith(
            status: Status.success,
            data: FinanceEntriesPage(
              total: page.total,
              items: loaded.items.appended(page.items, keyOf: (e) => e.id),
            ),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
