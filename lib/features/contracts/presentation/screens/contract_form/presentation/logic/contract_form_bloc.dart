import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../models/contract_change.dart';
import '../../data/contract_form_data_source.dart';
import '../../data/contract_form_model_request.dart';
import 'contract_form_event.dart';

export 'contract_form_event.dart';

typedef ContractFormState = BaseState<ContractSaveResult>;

/// حفظ العقد (إنشاء أو تعديل، عادي أو مباشر).
///
/// بعد النجاح بيبلّغ [ContractsChangeNotifier] عشان الليستة والتفاصيل
/// وشاشة العميل يتحدّثوا. `metadata['isEdit']` بيحدد الرسالة والتنقّل.
class ContractFormBloc extends Bloc<SubmitContractFormEvent, ContractFormState> {
  final ContractFormDataSource _dataSource;
  final ContractsChangeNotifier _changes;

  ContractFormBloc(this._dataSource, this._changes) : super(const BaseState()) {
    // `droppable`: الضغطة التانية على "حفظ" أثناء الإرسال بتتجاهل،
    // من غيرها العقد كان ممكن يتعمل مرتين ويخصم المخزون مرتين.
    on<SubmitContractFormEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitContractFormEvent event,
    Emitter<ContractFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final contractId = event.contractId;
    final result = contractId == null
        ? await _dataSource.create(event.request)
        : await _dataSource.update(contractId, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (saved) {
        final clientId = saved.clientId ?? event.request.clientId;
        _changes.notify(
          ContractSaved(saved.id, isEdit: event.isEdit, clientId: clientId),
        );
        emit(
          state.copyWith(
            status: Status.success,
            data: saved,
            metadata: {'isEdit': event.isEdit},
          ),
        );
      },
    );
  }
}
