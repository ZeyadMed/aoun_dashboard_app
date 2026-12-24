import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../models/contract_change.dart';
import '../../data/contracts_list_data_source.dart';
import '../../data/contracts_list_model_request.dart';
import 'contracts_list_event.dart';

export 'contracts_list_event.dart';

typedef ContractsListState = BaseState<PaginatedResponse<ContractListItem>>;

/// ليستة المبيعات: بحث وفلاتر وتحميل صفحات.
class ContractsListBloc extends Bloc<ContractsListEvent, ContractsListState> {
  final ContractsListDataSource _dataSource;
  late final StreamSubscription<ContractChange> _changesSub;

  /// البحث والفلاتر الحالية — مصدر الحقيقة للـ query.
  ContractsListParams _params = const ContractsListParams();

  /// بيزيد مع كل تغيير في الفلاتر أو إعادة تحميل.
  ///
  /// أي رد يوصل بـ generation قديم بيتجاهل، عشان رد بطيء لفلتر قديم
  /// ميكتبش فوق نتيجة الفلتر الجديد (البحث والفلتر والـ load more
  /// handlers منفصلة، فالـ `restartable` لوحده مش كفاية).
  int _generation = 0;

  ContractsListBloc(this._dataSource, ContractsChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadContractsEvent>(_onLoad, transformer: restartable());
    on<LoadMoreContractsEvent>(_onLoadMore, transformer: droppable());
    on<SearchContractsEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
    on<ApplyContractsFilterEvent>(_onFilter, transformer: restartable());
    on<ContractsListChangedEvent>(_onChanged, transformer: sequential());

    _changesSub =
        changes.changes.listen((c) => add(ContractsListChangedEvent(c)));
  }

  ContractsListParams get params => _params;

  ContractsFilter get filter => _params.filter;

  // ─── First page ──────────────────────────────────────────────

  Future<void> _onLoad(
    LoadContractsEvent event,
    Emitter<ContractsListState> emit,
  ) =>
      _reload(emit, keepItems: !event.reset);

  Future<void> _onSearch(
    SearchContractsEvent event,
    Emitter<ContractsListState> emit,
  ) async {
    final search = event.search.trim();
    if (search == _params.search) return;

    _params = _params.copyWith(search: search);
    await _reload(emit, keepItems: false);
  }

  Future<void> _onFilter(
    ApplyContractsFilterEvent event,
    Emitter<ContractsListState> emit,
  ) async {
    if (event.filter == _params.filter) return;

    _params = _params.copyWith(filter: event.filter);
    await _reload(emit, keepItems: false);
  }

  /// بتحمّل الصفحة الأولى بالفلاتر الحالية.
  ///
  /// [keepItems] = `false` بيفضّي الليستة (فلتر أو بحث جديد — البيانات
  /// القديمة مبقتش مطابقة).
  Future<void> _reload(
    Emitter<ContractsListState> emit, {
    required bool keepItems,
  }) async {
    final generation = ++_generation;
    _params = _params.copyWith(page: _params.page.copyWith(pageIndex: 1));

    emit(
      state.copyWith(
        status: Status.loading,
        data: keepItems ? state.data : const PaginatedResponse(),
      ),
    );

    final result = await _dataSource.getContracts(params: _params);
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(state.copyWith(status: Status.success, data: data)),
    );
  }

  // ─── Next page ───────────────────────────────────────────────

  Future<void> _onLoadMore(
    LoadMoreContractsEvent event,
    Emitter<ContractsListState> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final next = _params.copyWith(
      page: _params.page.copyWith(pageIndex: current.pageIndex + 1),
    );
    final result = await _dataSource.getContracts(params: next);

    // الفلاتر اتغيّرت أثناء التحميل — الصفحة دي مبقتش تخص الليستة الحالية.
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.isLoadingMoreFailure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) {
        _params = next;
        emit(
          state.copyWith(
            status: Status.success,
            data: (state.data ?? current).appended(data, keyOf: (c) => c.id),
          ),
        );
      },
    );
  }

  // ─── Changes from other screens ──────────────────────────────

  Future<void> _onChanged(
    ContractsListChangedEvent event,
    Emitter<ContractsListState> emit,
  ) async {
    switch (event.change) {
      // عقد جديد أو متعدّل أو دفعاته اتغيّرت: المبالغ والحالة بتتحسب على
      // السيرفر، فبنعيد التحميل من غير ما نفضّي الليستة.
      case ContractSaved() ||
            ContractsCreatedFromOrder() ||
            ContractPaymentsChanged():
        await _reload(emit, keepItems: true);

      // الإلغاء بيرد المقدم ويمسح الجدول — بنحدّث الحالة محلياً عشان
      // المستخدم ميفقدش مكانه، والأرقام الدقيقة في التفاصيل.
      case ContractCancelled(:final id):
        _patch(emit, id, ContractStatus.cancelled);

      case ContractDeleted(:final id):
        _remove(emit, id);
    }
  }

  void _patch(Emitter<ContractsListState> emit, int id, ContractStatus status) {
    final current = state.data;
    if (current == null) return;

    final index = current.data.indexWhere((c) => c.id == id);
    if (index == -1) return;

    final updated = current.data[index].copyWith(status: status);

    emit(
      state.copyWith(
        data: current.copyWith(
          data: [...current.data]..[index] = updated,
        ),
      ),
    );
  }

  void _remove(Emitter<ContractsListState> emit, int id) {
    final current = state.data;
    if (current == null || !current.data.any((c) => c.id == id)) return;

    emit(
      state.copyWith(
        data: current.copyWith(
          data: current.data.where((c) => c.id != id).toList(),
          count: current.count > 0 ? current.count - 1 : 0,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
