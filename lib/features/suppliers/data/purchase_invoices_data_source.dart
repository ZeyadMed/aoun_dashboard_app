import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/purchase_invoice_model.dart';
import '../models/purchase_invoice_request.dart';

/// فواتير الشراء: الليستة والملخص والتفاصيل، والإنشاء والتعديل (مخزنية
/// أو مباشرة)، والتأكيد والدفع والحذف.
///
/// كل العمليات بترجع تفاصيل الفاتورة بعد التحديث (ما عدا الحذف).
abstract interface class PurchaseInvoicesDataSource {
  /// الأحدث الأول — ⚠️ فيها المسودات، عكس كشف الحساب.
  Future<Either<Failure, PaginatedResponse<PurchaseInvoiceListItem>>>
  getInvoices({
    required PageParams page,
    String search = '',
    PurchaseInvoicesFilter filter = const PurchaseInvoicesFilter(),
  });

  /// 403 للمندوب.
  Future<Either<Failure, PurchaseInvoicesSummary>> getSummary();

  /// 404 "فاتورة شراء المورد غير موجودة.".
  Future<Either<Failure, PurchaseInvoiceDetails>> getInvoice(int id);

  /// المخزنية على `supplier-purchase-invoices`، والمباشرة على `/direct`.
  Future<Either<Failure, PurchaseInvoiceDetails>> createInvoice(
    PurchaseInvoiceRequest request,
  );

  /// ⚠️ endpoint الفاتورة المباشرة مختلف — بيتحدد من `request.isDirect`.
  Future<Either<Failure, PurchaseInvoiceDetails>> updateInvoice(
    int id,
    PurchaseInvoiceRequest request,
  );

  /// [treasuryId] = `null` → الخزنة المحفوظة على الفاتورة.
  Future<Either<Failure, PurchaseInvoiceDetails>> confirmDraft(
    int id, {
    int? treasuryId,
  });

  /// دفعة على الفاتورة دي بس — مبتتعدلش ولا بتتحذف.
  Future<Either<Failure, PurchaseInvoiceDetails>> payInvoice(
    int id,
    SupplierPaymentRequest request,
  );

  /// بيلغي كل أثرها (المخزن والخزن).
  Future<Either<Failure, String?>> deleteInvoice(int id);
}

class PurchaseInvoicesDataSourceImpl implements PurchaseInvoicesDataSource {
  final GenericDataSource genericDataSource;

  PurchaseInvoicesDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<PurchaseInvoiceListItem>>>
  getInvoices({
    required PageParams page,
    String search = '',
    PurchaseInvoicesFilter filter = const PurchaseInvoicesFilter(),
  }) => genericDataSource.sendRaw<PaginatedResponse<PurchaseInvoiceListItem>>(
    method: HttpMethod.get,
    endpoint: Endpoints.purchaseInvoices,
    queryParameters: {
      ...page.toJson(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
      ...filter.toQuery(),
    },
    parse: (body) => PaginatedResponse<PurchaseInvoiceListItem>.fromJson(
      TreasuryResponse.unwrap(body),
      PurchaseInvoiceListItem.fromJson,
    ),
  );

  @override
  Future<Either<Failure, PurchaseInvoicesSummary>> getSummary() =>
      genericDataSource.sendRaw<PurchaseInvoicesSummary>(
        method: HttpMethod.get,
        endpoint: Endpoints.purchaseInvoicesSummary,
        parse: (body) =>
            PurchaseInvoicesSummary.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, PurchaseInvoiceDetails>> getInvoice(int id) =>
      _details(HttpMethod.get, Endpoints.purchaseInvoice(id));

  @override
  Future<Either<Failure, PurchaseInvoiceDetails>> createInvoice(
    PurchaseInvoiceRequest request,
  ) => _details(
    HttpMethod.post,
    request.isDirect
        ? Endpoints.directPurchaseInvoices
        : Endpoints.purchaseInvoices,
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, PurchaseInvoiceDetails>> updateInvoice(
    int id,
    PurchaseInvoiceRequest request,
  ) => _details(
    HttpMethod.put,
    request.isDirect
        ? Endpoints.directPurchaseInvoice(id)
        : Endpoints.purchaseInvoice(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, PurchaseInvoiceDetails>> confirmDraft(
    int id, {
    int? treasuryId,
  }) => _details(
    HttpMethod.post,
    Endpoints.purchaseInvoiceConfirm(id),
    data: {'treasuryId': treasuryId},
  );

  @override
  Future<Either<Failure, PurchaseInvoiceDetails>> payInvoice(
    int id,
    SupplierPaymentRequest request,
  ) => _details(
    HttpMethod.post,
    Endpoints.purchaseInvoicePayments(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> deleteInvoice(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.purchaseInvoice(id),
        parse: TreasuryResponse.message,
      );

  Future<Either<Failure, PurchaseInvoiceDetails>> _details(
    HttpMethod method,
    String endpoint, {
    Map<String, dynamic>? data,
  }) => genericDataSource.sendRaw<PurchaseInvoiceDetails>(
    method: method,
    endpoint: endpoint,
    data: data,
    parse: (body) =>
        PurchaseInvoiceDetails.fromJson(TreasuryResponse.object(body)),
  );
}
