import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../data/client_details_data_source.dart';
import '../../data/client_details_model_request.dart';
import 'client_contracts_event.dart';

export 'client_contracts_event.dart';

typedef ClientContractsState = BaseState<ClientContractsResponse>;

/// عقود العميل + الملخص، مع تحميل صفحات وفلتر المندوب.
class ClientContractsBloc
    extends Bloc<ClientContractsEvent, ClientContractsState> {
  final ClientDetailsDataSource _dataSource;

  int? _clientId;
  ClientContractsParams _params = const ClientContractsParams();

  /// انظر الشرح في `ClientsListBloc._generation`.
  int _generation = 0;

  /// المناديب اللي ظهروا في العقود المحمّلة — بيتعرضوا كـ Chips للفلترة.
  ///
  /// مفيش endpoint لليستة المناديب في الموديول ده، فبنجمّعهم من العقود
  /// نفسها، ومش بنمسحهم لما الفلتر يتغيّر عشان الـ Chips متختفيش.
  final Map<int, String> _representatives = {};

  ClientContractsBloc(this._dataSource) : super(const BaseState()) {
    on<LoadClientContractsEvent>(_onLoad, transformer: restartable());
    on<LoadMoreClientContractsEvent>(_onLoadMore, transformer: droppable());
    on<FilterContractsByRepresentativeEvent>(
      _onFilter,
      transformer: restartable(),
    );
  }

  ClientContractsParams get params => _params;

  Map<int, String> get representatives => Map.unmodifiable(_representatives);

  Future<void> _onLoad(
    LoadClientContractsEvent event,
    Emitter<ClientContractsState> emit,
  ) async {
    _clientId = event.clientId;
    await _reload(emit, keepItems: !event.reset);
  }

  Future<void> _onFilter(
    FilterContractsByRepresentativeEvent event,
    Emitter<ClientContractsState> emit,
  ) async {
    if (event.representativeId == _params.representativeId &&
        event.representativeName == _params.representativeName) {
      return;
    }

    _params = _params.withRepresentative(
      event.representativeId,
      name: event.representativeName,
    );
    await _reload(emit, keepItems: false);
  }

  Future<void> _reload(
    Emitter<ClientContractsState> emit, {
    required bool keepItems,
  }) async {
    final clientId = _clientId;
    if (clientId == null) return;

    final generation = ++_generation;
    _params = _params.copyWith(page: _params.page.copyWith(pageIndex: 1));

    final previous = state.data ?? const ClientContractsResponse();
    emit(
      state.copyWith(
        status: Status.loading,
        // بنحتفظ بالملخص عشان كروت الإحصائيات فوق متترعشش.
        data: keepItems
            ? previous
            : ClientContractsResponse(summary: previous.summary),
      ),
    );

    final result = await _dataSource.getContracts(
      clientId: clientId,
      params: _params,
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
      (data) {
        _collectRepresentatives(data);
        emit(state.copyWith(status: Status.success, data: data));
      },
    );
  }

  Future<void> _onLoadMore(
    LoadMoreClientContractsEvent event,
    Emitter<ClientContractsState> emit,
  ) async {
    final clientId = _clientId;
    final current = state.data;
    if (clientId == null ||
        current == null ||
        !current.items.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final next = _params.copyWith(
      page: _params.page.copyWith(pageIndex: current.items.pageIndex + 1),
    );
    final result = await _dataSource.getContracts(
      clientId: clientId,
      params: next,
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
      (data) {
        _params = next;
        _collectRepresentatives(data);
        emit(
          state.copyWith(
            status: Status.success,
            data: current.appended(data),
          ),
        );
      },
    );
  }

  void _collectRepresentatives(ClientContractsResponse data) {
    for (final contract in data.items.data) {
      final id = contract.representativeId;
      final name = contract.representativeName;
      if (id != null &&
          id != ClientContractsParams.managementRepresentativeId &&
          name != null) {
        _representatives[id] = name;
      }
    }
  }
}
