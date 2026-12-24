import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/purchase_invoices_data_source.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/supplier_change.dart';

class LoadPurchaseInvoicesSummaryEvent extends Equatable {
  const LoadPurchaseInvoicesSummaryEvent();

  @override
  List<Object?> get props => [];
}

typedef PurchaseInvoicesSummaryState = BaseState<PurchaseInvoicesSummary>;

/// كروت ملخص الفواتير — للأدمن بس (المندوب بياخد 403، فمبيتحمّلش له).
class PurchaseInvoicesSummaryBloc
    extends Bloc<LoadPurchaseInvoicesSummaryEvent, PurchaseInvoicesSummaryState> {
  final PurchaseInvoicesDataSource _dataSource;
  StreamSubscription<SupplierChange>? _changesSub;

  PurchaseInvoicesSummaryBloc(this._dataSource, SupplierChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadPurchaseInvoicesSummaryEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen(
      (_) => add(const LoadPurchaseInvoicesSummaryEvent()),
    );
  }

  Future<void> _onLoad(
    LoadPurchaseInvoicesSummaryEvent event,
    Emitter<PurchaseInvoicesSummaryState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));
    final result = await _dataSource.getSummary();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(state.copyWith(status: Status.success, data: summary)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
