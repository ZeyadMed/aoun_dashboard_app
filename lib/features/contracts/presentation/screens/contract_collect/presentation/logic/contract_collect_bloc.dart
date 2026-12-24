import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/installments_data_source.dart';
import '../../../../../models/contract_change.dart';
import '../../../../../models/installment_payment_models.dart';
import '../../data/contract_collect_model_request.dart';
import 'contract_collect_event.dart';

export 'contract_collect_event.dart';

typedef ContractCollectState = BaseState<PaymentResult>;

/// تحصيل دفعة أو تعديلها.
///
/// `data`: رد السيرفر (السند والأقساط اللي اتغطت).
/// `metadata['draft']`: الـ [PaymentDraft] اللي اتبعت — شاشة النجاح
/// والإيصال بيبنوا منه.
///
/// بعد النجاح بيبلّغ [ContractsChangeNotifier] عشان تفاصيل العقد وشاشة
/// العميل وليستة المبيعات يتحدّثوا.
class ContractCollectBloc extends Bloc<SubmitPaymentEvent, ContractCollectState> {
  final InstallmentsDataSource _dataSource;
  final ContractsChangeNotifier _changes;

  ContractCollectBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الإرسال بتتجاهل — مفيش دفعتين.
    on<SubmitPaymentEvent>(_onSubmit, transformer: droppable());
  }

  /// الدفعة اللي اتبعتت آخر مرة.
  PaymentDraft? get draft => state.metadata['draft'] as PaymentDraft?;

  Future<void> _onSubmit(
    SubmitPaymentEvent event,
    Emitter<ContractCollectState> emit,
  ) async {
    final draft = event.draft;
    emit(
      state.copyWith(status: Status.loading, metadata: {'draft': draft}),
    );

    final voucherId = draft.voucherId;
    final result = voucherId == null
        ? await _dataSource.pay(draft.request)
        : await _dataSource.updatePayment(voucherId, draft.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) {
        _changes.notify(
          ContractPaymentsChanged(
            draft.request.contractId,
            clientId: draft.client.id,
          ),
        );
        emit(state.copyWith(status: Status.success, data: data));
      },
    );
  }
}
