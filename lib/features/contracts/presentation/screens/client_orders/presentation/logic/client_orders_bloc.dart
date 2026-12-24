import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../data/client_orders_data_source.dart';
import '../../data/client_orders_model_request.dart';
import 'client_orders_event.dart';

export 'client_orders_event.dart';

typedef ClientOrdersState = BaseState<PaginatedResponse<ClientOrder>>;

/// طلبات تطبيق العملاء: بحث وتحميل صفحات.
///
/// السيرفر مش بيفلتر بالحالة، فكل الحالات بتتحمّل هنا والتبويبات
/// بتفلتر في الواجهة.
class ClientOrdersBloc extends Bloc<ClientOrdersEvent, ClientOrdersState> {
  final ClientOrdersDataSource _dataSource;

  ClientOrdersParams _params = const ClientOrdersParams();

  /// أي رد قديم بعد بحث جديد أو إعادة تحميل بيتجاهل.
  int _generation = 0;

  ClientOrdersBloc(this._dataSource) : super(const BaseState()) {
    on<LoadClientOrdersEvent>(_onLoad, transformer: restartable());
    on<LoadMoreClientOrdersEvent>(_onLoadMore, transformer: droppable());
    on<SearchClientOrdersEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
    on<ClientOrderStatusChangedEvent>(_onStatusChanged);
  }

  ClientOrdersParams get params => _params;

  Future<void> _onLoad(
    LoadClientOrdersEvent event,
    Emitter<ClientOrdersState> emit,
  ) =>
      _reload(emit, keepItems: !event.reset);

  Future<void> _onSearch(
    SearchClientOrdersEvent event,
    Emitter<ClientOrdersState> emit,
  ) async {
    final search = event.search.trim();
    if (search == _params.search) return;

    _params = _params.copyWith(search: search);
    await _reload(emit, keepItems: false);
  }

  Future<void> _reload(
    Emitter<ClientOrdersState> emit, {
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

    final result = await _dataSource.getOrders(params: _params);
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

  Future<void> _onLoadMore(
    LoadMoreClientOrdersEvent event,
    Emitter<ClientOrdersState> emit,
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
    final result = await _dataSource.getOrders(params: next);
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
            data: (state.data ?? current).appended(data, keyOf: (o) => o.id),
          ),
        );
      },
    );
  }

  void _onStatusChanged(
    ClientOrderStatusChangedEvent event,
    Emitter<ClientOrdersState> emit,
  ) {
    final current = state.data;
    if (current == null) return;

    final index = current.data.indexWhere((o) => o.id == event.id);
    if (index == -1) return;

    final updated = current.data[index].copyWith(status: event.status);
    emit(
      state.copyWith(
        data: current.copyWith(data: [...current.data]..[index] = updated),
      ),
    );
  }
}
