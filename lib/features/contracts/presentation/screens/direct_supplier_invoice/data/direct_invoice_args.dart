import '../../direct_contract/data/direct_contract_model_request.dart';

/// اللي شاشة فاتورة المورد بتفتح بيه (`extra` في الـ route).
///
/// الشاشة مبتحفظش حاجة — بترجع [SupplierInvoiceDraft] بـ `pop`.
class DirectInvoiceArgs {
  /// الـ draft الحالي، أو الفاتورة المربوطة في التعديل، أو `null`.
  final SupplierInvoiceDraft? seed;

  /// فيه draft بالفعل ← "تعديل فاتورة المورد" و"تحديث الفاتورة".
  final bool isEditDraft;

  /// مورد العقد الحالي (لو مفيش seed).
  final int? supplierId;

  /// تاريخ البيع (لو مفيش seed).
  final DateTime? saleDate;

  const DirectInvoiceArgs({
    this.seed,
    this.isEditDraft = false,
    this.supplierId,
    this.saleDate,
  });
}
