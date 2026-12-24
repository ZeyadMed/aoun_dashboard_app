import 'package:equatable/equatable.dart';

import '../../../models/supplier_model.dart';

/// إضافة مورد ([supplierId] = `null`) أو تعديله.
class SaveSupplierEvent extends Equatable {
  final int? supplierId;
  final SupplierFormRequest request;

  const SaveSupplierEvent(this.request, {this.supplierId});

  @override
  List<Object?> get props => [supplierId, request];
}
