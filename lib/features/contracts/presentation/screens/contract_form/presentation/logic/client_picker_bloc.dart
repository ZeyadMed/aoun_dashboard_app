import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../clients/presentation/screens/clients_list/data/clients_list_data_source.dart';
import '../../../../../../clients/presentation/screens/clients_list/data/clients_list_model_request.dart';
import 'client_picker_event.dart';

export 'client_picker_event.dart';

typedef ClientPickerState = BaseState<PaginatedResponse<ClientListItem>>;

/// اختيار العميل في فورم العقد: بحث وتحميل صفحات.
///
/// بيستخدم ليستة العملاء نفسها مع `includeCashOnly: true`، عشان عملاء
/// الكاش يظهروا هنا كمان (في شاشة العملاء بيتخفوا).
class ClientPickerBloc extends Bloc<ClientPickerEvent, ClientPickerState> {
  final ClientsListDataSource _dataSource;

  ClientsListParams _params = const ClientsListParams(includeCashOnly: true);

  /// نفس فكرة ليستة العملاء: أي رد قديم بعد بحث جديد بيتجاهل.
  int _generation = 0;

  ClientPickerBloc(this._dataSource) : super(const BaseState()) {
    on<LoadClientPickerEvent>(_onLoad, transformer: restartable());
    on<LoadMoreClientPickerEvent>(_onLoadMore, transformer: droppable());
    on<SearchClientPickerEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
  }

  String get search => _params.search;

  Future<void> _onLoad(
    LoadClientPickerEvent event,
    Emitter<ClientPickerState> emit,
  ) =>
      _reload(emit);

  Future<void> _onSearch(
    SearchClientPickerEvent event,
    Emitter<ClientPickerState> emit,
  ) async {
    final search = event.search.trim();
    if (search == _params.search) return;

    _params = _params.copyWith(search: search);
    await _reload(emit);
  }

  Future<void> _reload(Emitter<ClientPickerState> emit) async {
    final generation = ++_generation;
    _params = _params.copyWith(page: const PageParams());

    emit(
      state.copyWith(status: Status.loading, data: const PaginatedResponse()),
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
      (data) =>
          emit(state.copyWith(status: Status.success, data: data.clients)),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreClientPickerEvent event,
    Emitter<ClientPickerState> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final next = _params.copyWith(page: _params.page.next);
    final result = await _dataSource.getClients(params: next);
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
            data: (state.data ?? current)
                .appended(data.clients, keyOf: (c) => c.id),
          ),
        );
      },
    );
  }
}
