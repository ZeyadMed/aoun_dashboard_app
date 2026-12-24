import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../suppliers/models/supplier_change.dart';
import '../../../../../../treasury/models/treasury_change.dart';
import '../../../../../data/contract_lookups_data_source.dart';
import '../../../../../models/contract_change.dart';
import '../../../contract_details/data/contract_details_data_source.dart';
import '../../data/direct_contract_data_source.dart';
import '../../data/direct_contract_errors.dart';
import '../../data/direct_contract_model_request.dart';
import 'direct_contract_event.dart';

export 'direct_contract_event.dart';

typedef DirectContractState = BaseState<DirectContractSaveResult>;

/// حفظ العقد المباشر (والفاتورة جواه) في **طلب واحد**.
///
/// - النجاح: بيبلّغ العقود والموردين والخزن، ويمسح كاش الـ lookups. في
///   الإنشاء بيجيب تفاصيل العقد (`metadata['details']`) عشان الطباعة/
///   المشاركة تتفتح على طول.
/// - الفشل: `errorMessage` = رسالة السيرفر مترجمة لعربي.
class DirectContractBloc
    extends Bloc<SubmitDirectContractEvent, DirectContractState> {
  final DirectContractDataSource _dataSource;
  final ContractDetailsDataSource _details;
  final ContractLookupsDataSource _lookups;
  final ContractsChangeNotifier _contracts;
  final SupplierChangeNotifier _suppliers;
  final TreasuryChangeNotifier _treasuries;

  DirectContractBloc(
    this._dataSource,
    this._details,
    this._lookups,
    this._contracts,
    this._suppliers,
    this._treasuries,
  ) : super(const BaseState()) {
    // `droppable`: ضغطة "حفظ" التانية أثناء الإرسال بتتجاهل، فالعقد
    // والفاتورة مبيتعملوش مرتين.
    on<SubmitDirectContractEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitDirectContractEvent event,
    Emitter<DirectContractState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, metadata: const {}));

    final id = event.contractId;
    final result = id == null
        ? await _dataSource.create(event.request)
        : await _dataSource.update(id, event.request);

    final saved = result.fold((failure) {
      final fallback = event.isEdit
          ? 'direct_contract.update_failed'
          : 'direct_contract.create_failed';
      emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: DirectContractErrors.translate(
            failure.message,
            fallback: fallback.tr(),
          ),
        ),
      );
      return null;
    }, (saved) => saved);
    if (saved == null) return;

    _lookups.clearCache();
    _contracts.notify(
      ContractSaved(
        saved.id,
        isEdit: event.isEdit,
        clientId: saved.clientId ?? event.request.clientId,
      ),
    );
    _suppliers.notify(SupplierChange.invoice);
    _treasuries.notify(TreasuryChange.operation);

    // للطباعة/المشاركة بعد الإنشاء — لو فشلت بنكمل من غيرها.
    final details = !event.isEdit && saved.id > 0
        ? (await _details.getDetails(id: saved.id)).fold((_) => null, (d) => d)
        : null;

    emit(
      state.copyWith(
        status: Status.success,
        data: saved,
        metadata: {'isEdit': event.isEdit, 'details': ?details},
      ),
    );
  }
}
