import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../data/installments_data_source.dart';
import '../../../../../models/contract_change.dart';
import '../../data/contract_details_data_source.dart';
import 'contract_actions_event.dart';

export 'contract_actions_event.dart';

typedef ContractActionsState = BaseState<ContractAction>;

/// أكشنز العقد: إلغاء وحذف العقد، وحذف دفعة، وإلغاء دفعات قسط.
///
/// منفصل عن [ContractDetailsBloc] عشان فشل أكشن (زي "لا يمكن إلغاء عقد
/// تم دفع أقساط فيه.") ميقلبش شاشة التفاصيل كلها لشاشة خطأ.
///
/// `data`: الأكشن الحالي أو آخر أكشن خلص.
class ContractActionsBloc
    extends Bloc<ContractActionsEvent, ContractActionsState> {
  final ContractDetailsDataSource _dataSource;
  final InstallmentsDataSource _installments;
  final ContractsChangeNotifier _changes;

  ContractActionsBloc(this._dataSource, this._installments, this._changes)
      : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء التنفيذ بتتجاهل.
    on<CancelContractEvent>(_onCancel, transformer: droppable());
    on<DeleteContractEvent>(_onDelete, transformer: droppable());
    on<DeletePaymentEvent>(_onDeletePayment, transformer: droppable());
    on<CancelInstallmentPaymentsEvent>(
      _onCancelInstallmentPayments,
      transformer: droppable(),
    );
  }

  Future<void> _onCancel(
    CancelContractEvent event,
    Emitter<ContractActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _dataSource.cancel(id: event.id),
        onSuccess: () => _changes.notify(
          ContractCancelled(event.id, clientId: event.clientId),
        ),
      );

  Future<void> _onDelete(
    DeleteContractEvent event,
    Emitter<ContractActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _dataSource.delete(id: event.id),
        onSuccess: () => _changes.notify(
          ContractDeleted(event.id, clientId: event.clientId),
        ),
      );

  Future<void> _onDeletePayment(
    DeletePaymentEvent event,
    Emitter<ContractActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _installments.deletePayment(event.voucherId),
        onSuccess: () => _notifyPayments(event),
      );

  Future<void> _onCancelInstallmentPayments(
    CancelInstallmentPaymentsEvent event,
    Emitter<ContractActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _installments.cancelInstallmentPayments(event.installmentId),
        onSuccess: () => _notifyPayments(event),
      );

  /// الأقساط والمبالغ وحالة العقد بتتحسب على السيرفر من جديد.
  void _notifyPayments(ContractActionsEvent event) => _changes.notify(
        ContractPaymentsChanged(event.id, clientId: event.clientId),
      );

  /// نفس التسلسل لكل الأكشنز: loading → طلب → success/failure.
  Future<void> _run(
    Emitter<ContractActionsState> emit,
    ContractActionsEvent event,
    Future<Either<Failure, void>> Function() request, {
    required void Function() onSuccess,
  }) async {
    emit(state.copyWith(status: Status.loading, data: event.action));

    final result = await request();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        onSuccess();
        emit(state.copyWith(status: Status.success));
      },
    );
  }
}
