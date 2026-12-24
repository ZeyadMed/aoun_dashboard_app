import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../data/contract_lookups_data_source.dart';
import '../../../../../models/lookup_models.dart';
import '../../data/direct_contract_data_source.dart';
import '../../data/direct_contract_model_request.dart';
import 'direct_contract_lookups_event.dart';

export 'direct_contract_lookups_event.dart';

typedef DirectContractLookupsState = BaseState<DirectContractLookups>;

/// العملاء والخزن والمناديب والموردين — بالتوازي ومرة واحدة.
///
/// **مش all-or-nothing**: أي قايمة تفشل بترجع فاضية والباقي بيكمل، والـ
/// status دايماً `success` بعد التحميل.
class DirectContractLookupsBloc
    extends Bloc<LoadDirectContractLookupsEvent, DirectContractLookupsState> {
  final DirectContractDataSource _dataSource;
  final ContractLookupsDataSource _lookups;

  DirectContractLookupsBloc(this._dataSource, this._lookups)
    : super(const BaseState(data: DirectContractLookups())) {
    on<LoadDirectContractLookupsEvent>(_onLoad, transformer: droppable());
  }

  Future<void> _onLoad(
    LoadDirectContractLookupsEvent event,
    Emitter<DirectContractLookupsState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final refresh = event.refresh;
    final (clients, treasuries, representatives, suppliers) = await (
      event.clients
          ? _dataSource.allClients()
          : Future.value(const Right<Failure, List<DirectClientOption>>([])),
      _lookups.treasuries(refresh: refresh),
      event.representatives
          ? _lookups.representatives(refresh: refresh)
          : Future.value(const Right<Failure, List<LookupItem>>([])),
      _lookups.suppliers(refresh: refresh),
    ).wait;

    emit(
      state.copyWith(
        status: Status.success,
        data: DirectContractLookups(
          clients: _orEmpty(clients),
          treasuries: _orEmpty(treasuries),
          // "الإدارة" (id = 0) بتتعرض كـ placeholder مش كاختيار.
          representatives: [
            for (final rep in _orEmpty(representatives))
              if (rep.id != 0) rep,
          ],
          suppliers: _orEmpty(suppliers),
        ),
      ),
    );
  }

  static List<T> _orEmpty<T>(Either<Failure, List<T>> result) =>
      result.fold((_) => <T>[], (list) => list);
}
