import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../models/client_change.dart';
import '../../data/clients_list_data_source.dart';
import '../../data/clients_list_model_request.dart';
import 'clients_list_event.dart';

export 'clients_list_event.dart';

/// بلوك ليستة العملاء: بحث وفلترة وتحميل صفحات.
///
/// `data` = [ClientsListResponse] عشان نحتفظ بـ `overdueClientsCount`
/// جنب الليستة.
class ClientsListBloc
    extends Bloc<ClientsListEvent, BaseState<ClientsListResponse>> {
  final ClientsListDataSource _dataSource;
  late final StreamSubscription<ClientChange> _changesSub;

  /// الفلاتر الحالية — مصدر الحقيقة للـ query.
  ClientsListParams _params = const ClientsListParams();

  /// بيزيد مع كل تغيير في الفلاتر أو إعادة تحميل.
  ///
  /// أي رد يوصل بـ generation قديم بيتجاهل، عشان رد بطيء لفلتر قديم
  /// ميكتبش فوق نتيجة الفلتر الجديد (البحث والفلتر والـ load more
  /// handlers منفصلة، فالـ `restartable` لوحده مش كفاية).
  int _generation = 0;

  ClientsListBloc(this._dataSource, ClientsChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadClientsEvent>(_onLoad, transformer: restartable());
    on<LoadMoreClientsEvent>(_onLoadMore, transformer: droppable());
    on<SearchClientsEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
    on<ToggleOverdueFilterEvent>(_onToggleFilter, transformer: restartable());
    on<ClientChangedEvent>(_onClientChanged, transformer: sequential());

    _changesSub = changes.changes.listen((c) => add(ClientChangedEvent(c)));
  }

  ClientsListParams get params => _params;

  bool get hasMore => state.data?.clients.hasMore ?? false;

  // ─── First page ──────────────────────────────────────────────

  Future<void> _onLoad(
    LoadClientsEvent event,
    Emitter<BaseState<ClientsListResponse>> emit,
  ) =>
      _reload(emit, keepItems: !event.reset);

  Future<void> _onSearch(
    SearchClientsEvent event,
    Emitter<BaseState<ClientsListResponse>> emit,
  ) async {
    final search = event.search.trim();
    if (search == _params.search) return;

    _params = _params.copyWith(search: search);
    await _reload(emit, keepItems: false);
  }

  Future<void> _onToggleFilter(
    ToggleOverdueFilterEvent event,
    Emitter<BaseState<ClientsListResponse>> emit,
  ) async {
    if (event.onlyOverdue == _params.onlyOverdue) return;

    _params = _params.copyWith(onlyOverdue: event.onlyOverdue);
    await _reload(emit, keepItems: false);
  }

  /// بتحمّل الصفحة الأولى بالفلاتر الحالية.
  ///
  /// [keepItems] = `false` بيفضّي الليستة (فلتر أو بحث جديد — البيانات
  /// القديمة مبقتش مطابقة)، بس بيحتفظ بعدّاد المتأخرين عشان الـ Chip
  /// متترعشش لصفر.
  Future<void> _reload(
    Emitter<BaseState<ClientsListResponse>> emit, {
    required bool keepItems,
  }) async {
    final generation = ++_generation;
    _params = _params.copyWith(page: _params.page.copyWith(pageIndex: 1));

    final previous = state.data ?? const ClientsListResponse();
    emit(
      state.copyWith(
        status: Status.loading,
        data: keepItems
            ? previous
            : ClientsListResponse(
                overdueClientsCount: previous.overdueClientsCount,
              ),
      ),
    );

    final result = await _dataSource.getClients(params: _params);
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
    LoadMoreClientsEvent event,
    Emitter<BaseState<ClientsListResponse>> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.clients.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final next = _params.copyWith(
      page: _params.page.copyWith(pageIndex: current.clients.pageIndex + 1),
    );
    final result = await _dataSource.getClients(params: next);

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
            data: (state.data ?? current).appended(data),
          ),
        );
      },
    );
  }

  // ─── Changes from other screens ──────────────────────────────

  Future<void> _onClientChanged(
    ClientChangedEvent event,
    Emitter<BaseState<ClientsListResponse>> emit,
  ) async {
    final change = event.change;

    switch (change) {
      // عميل جديد: الحقول المحسوبة (التقييم، الحالة...) بتيجي من السيرفر،
      // والترتيب "الأحدث الأول" — فبنعيد التحميل من غير ما نفضّي الليستة.
      case ClientCreated():
        await _reload(emit, keepItems: true);

      case ClientUpdated(:final client):
        _patch(
          emit,
          change.id,
          (c) => c.copyWith(
            fullName: client.fullName,
            phoneNumber: client.phoneNumber,
            address: client.address,
            isActive: client.isActive,
            imageUrl: client.imageUrl,
          ),
        );

      case ClientActiveToggled(:final isActive):
        _patch(emit, change.id, (c) => c.copyWith(isActive: isActive));

      case ClientDeleted():
        _remove(emit, change.id);
    }
  }

  /// بتعدّل عميل واحد في الليستة من غير إعادة تحميل.
  void _patch(
    Emitter<BaseState<ClientsListResponse>> emit,
    int id,
    ClientListItem Function(ClientListItem) update,
  ) {
    final current = state.data;
    if (current == null || !current.clients.data.any((c) => c.id == id)) {
      return;
    }

    emit(
      state.copyWith(
        data: current.copyWith(
          clients: current.clients.copyWith(
            data: [
              for (final c in current.clients.data) c.id == id ? update(c) : c,
            ],
          ),
        ),
      ),
    );
  }

  /// بتشيل عميل من الليستة وبتنقّص العدّاد.
  void _remove(Emitter<BaseState<ClientsListResponse>> emit, int id) {
    final current = state.data;
    if (current == null || !current.clients.data.any((c) => c.id == id)) {
      return;
    }

    final PaginatedResponse<ClientListItem> page = current.clients;
    emit(
      state.copyWith(
        data: current.copyWith(
          clients: page.copyWith(
            data: page.data.where((c) => c.id != id).toList(),
            count: page.count > 0 ? page.count - 1 : 0,
          ),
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
