import 'dart:async';

import 'package:rxdart/rxdart.dart';

import '../../contracts/models/contract_change.dart';
import '../../suppliers/models/supplier_change.dart';

/// مصدر التغيير في موديول المخازن والمنتجات.
///
/// - [warehouse]: إضافة/تعديل/حذف مخزن.
/// - [product]: إضافة/تعديل/حذف منتج.
/// - [category]: إضافة/تعديل/حذف تصنيف.
/// - [stock]: الكميات اتغيّرت من بره الموديول (فاتورة شراء، أو عقد
///   اتعمل/اتلغى/اتحذف).
enum InventoryChange { warehouse, product, category, stock }

/// قناة بث التغييرات بين شاشات المخازن والمنتجات. بتتسجّل
/// `registerLazySingleton`.
///
/// المخزون نفسه مبيتعدلش من الموديول ده — بيتغيّر من فواتير الشراء
/// والعقود بس، فالقناة بتسمع لقنواتهم وبتحوّلهم لـ [InventoryChange.stock].
class InventoryChangeNotifier {
  InventoryChangeNotifier({
    required SupplierChangeNotifier supplierChanges,
    required ContractsChangeNotifier contractChanges,
  }) : _external = MergeStream<InventoryChange>([
         supplierChanges.changes
             .where((c) => c == SupplierChange.invoice)
             .map((_) => InventoryChange.stock),
         contractChanges.changes
             .where((c) => c is! ContractPaymentsChanged)
             .map((_) => InventoryChange.stock),
       ]).asBroadcastStream();

  final StreamController<InventoryChange> _controller =
      StreamController<InventoryChange>.broadcast();
  final Stream<InventoryChange> _external;

  /// كل التغييرات: اللي من الموديول نفسه + الكميات من بره.
  Stream<InventoryChange> get changes =>
      MergeStream([_controller.stream, _external]);

  /// التغييرات اللي من نوع معيّن بس.
  Stream<InventoryChange> where(Set<InventoryChange> kinds) =>
      changes.where(kinds.contains);

  void notify(InventoryChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
