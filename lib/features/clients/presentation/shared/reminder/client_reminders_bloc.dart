import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../../core/params/params.dart';
import '../../screens/client_details/data/client_details_data_source.dart';
import '../../screens/client_details/data/client_details_model_request.dart';
import 'client_reminders.dart';

/// بيحمّل موقف عقود العميل. [contractId] = عقد واحد بس.
class LoadClientRemindersEvent extends Equatable {
  final int clientId;
  final int? contractId;

  const LoadClientRemindersEvent(this.clientId, {this.contractId});

  @override
  List<Object?> get props => [clientId, contractId];
}

typedef ClientRemindersState = BaseState<ClientReminders>;

/// بيانات رسايل التذكير: العقود النشطة اللي عليها باقي، والمتأخر في كل عقد.
///
/// أي طلب يفشل → الكل بيفشل: مينفعش رسالة بمبلغ ناقص توصل للعميل.
class ClientRemindersBloc
    extends Bloc<LoadClientRemindersEvent, ClientRemindersState> {
  final ClientDetailsDataSource _dataSource;

  ClientRemindersBloc(this._dataSource) : super(const BaseState()) {
    on<LoadClientRemindersEvent>(_onLoad);
  }

  /// كشوف مع بعض بالكتير عشان السيرفر.
  static const int _chunk = 5;

  Future<void> _onLoad(
    LoadClientRemindersEvent event,
    Emitter<ClientRemindersState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));
    final result = await _load(event);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (reminders) =>
          emit(state.copyWith(status: Status.success, data: reminders)),
    );
  }

  Future<Either<Failure, ClientReminders>> _load(
    LoadClientRemindersEvent event,
  ) async {
    final details = await _dataSource.getDetails(id: event.clientId);
    final contracts = await fetchAllPages<ClientContract>((page) async {
      final result = await _dataSource.getContracts(
        clientId: event.clientId,
        params: ClientContractsParams(page: page),
      );
      return result.fold((f) => Left(f), (r) => Right(r.items));
    });

    return details.fold(
      (failure) async => Left(failure),
      (response) => contracts.fold((failure) async => Left(failure), (
        all,
      ) async {
        final due = [
          for (final c in all)
            if (c.isDue &&
                (event.contractId == null || c.id == event.contractId))
              c,
        ];
        final reminders = await _withOverdue(event.clientId, due);
        return reminders.fold(
          (failure) => Left(failure),
          (list) => Right(
            ClientReminders.group(
              clientName: response.client.fullName,
              phone: response.client.whatsappOrPhone,
              contracts: list,
            ),
          ),
        );
      }),
    );
  }

  Future<Either<Failure, List<ContractReminder>>> _withOverdue(
    int clientId,
    List<ClientContract> contracts,
  ) async {
    final reminders = <ContractReminder>[];
    for (var i = 0; i < contracts.length; i += _chunk) {
      final chunk = contracts.skip(i).take(_chunk).toList();
      final results = await Future.wait([
        for (final contract in chunk) _overdueOf(clientId, contract),
      ]);
      for (final (index, result) in results.indexed) {
        final contract = chunk[index];
        final failure = result.fold<Failure?>((f) => f, (overdue) {
          reminders.add(
            ContractReminder(
              contractId: contract.id,
              productNames: contract.productNames,
              representativeId: contract.representativeId,
              representativeName: contract.representativeName,
              overdue: overdue,
              remaining: contract.remainingAmount,
            ),
          );
          return null;
        });
        if (failure != null) return Left(failure);
      }
    }
    return Right(reminders);
  }

  /// `overdueAmount` من العقد نفسه لو السيرفر بيرجّعه، وإلا من كشف العقد.
  Future<Either<Failure, num>> _overdueOf(
    int clientId,
    ClientContract contract,
  ) async {
    final overdue = contract.overdueAmount;
    if (overdue != null) return Right(overdue);

    final result = await _dataSource.getStatement(
      clientId: clientId,
      contractId: contract.id,
    );
    return result.fold(
      (failure) => Left(failure),
      (statement) => statement == null
          ? Left(NotFoundFailure(message: 'contract ${contract.id}'))
          : Right(statement.overdueAmount),
    );
  }
}
