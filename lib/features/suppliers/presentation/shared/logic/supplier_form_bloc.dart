import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../data/suppliers_data_source.dart';
import '../../../models/supplier_change.dart';
import '../../../models/supplier_model.dart';
import 'supplier_form_event.dart';

export 'supplier_form_event.dart';

typedef SupplierFormState = BaseState<Supplier>;

/// حفظ المورد (إضافة أو تعديل). `data` بعد النجاح = المورد زي ما السيرفر
/// رجّعه (عشان يتختار في فورم الفاتورة).
///
/// 409 (موبايل مكرر) بيرجع `ValidationFailure.isConflict` والرسالة بتظهر
/// تحت حقل الموبايل.
class SupplierFormBloc extends Bloc<SaveSupplierEvent, SupplierFormState> {
  final SuppliersDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final SupplierChangeNotifier _changes;

  SupplierFormBloc(this._dataSource, this._lookups, this._changes)
    : super(const BaseState()) {
    on<SaveSupplierEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveSupplierEvent event,
    Emitter<SupplierFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.supplierId;
    final result = id == null
        ? await _dataSource.createSupplier(event.request)
        : await _dataSource.updateSupplier(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (supplier) {
        // قايمة الاختيار متخزّنة في الكاش — تتحدّث عشان الاسم الجديد يظهر.
        unawaited(_lookups.suppliers(refresh: true));
        _changes.notify(SupplierChange.supplier);
        emit(state.copyWith(status: Status.success, data: supplier));
      },
    );
  }
}
