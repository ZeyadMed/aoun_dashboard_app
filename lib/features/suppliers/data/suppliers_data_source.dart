import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/purchase_invoice_request.dart';
import '../models/supplier_model.dart';
import '../models/supplier_statement_model.dart';

/// الموردين: الليستة، والإضافة والتعديل والحذف، وكشف الحساب، والدفعات
/// المباشرة.
///
/// الردود بتتقري بـ [TreasuryResponse] عشان تقبل الشكلين (بالـ wrapper
/// `{statusCode, message, data}` أو من غيره).
///
/// ⚠️ `suppliers/lookup` في `ContractLookupsDataSource.suppliers` (متخزّن
/// في الكاش) — متعملهوش هنا تاني.
abstract interface class SuppliersDataSource {
  /// البحث في الاسم أو الموبايل أو العنوان. الأحدث الأول.
  Future<Either<Failure, SuppliersPage>> getSuppliers({
    required PageParams page,
    String search = '',
  });

  Future<Either<Failure, Supplier>> createSupplier(SupplierFormRequest request);

  /// 404 "المورد غير موجود." لو المندوب مش هو اللي ضافه.
  Future<Either<Failure, Supplier>> updateSupplier(
    int id,
    SupplierFormRequest request,
  );

  /// 400 لو عليه فواتير (حتى المسودة).
  Future<Either<Failure, String?>> deleteSupplier(int id);

  Future<Either<Failure, SupplierStatement>> getStatement(
    int id, {
    SupplierStatementFilter filter = const SupplierStatementFilter(),
  });

  /// مبلغ واحد بيتوزّع على الفواتير اللي لسه متسددتش من الأقدم.
  Future<Either<Failure, SupplierPaymentResult>> createPayment(
    int supplierId,
    SupplierPaymentRequest request,
  );

  Future<Either<Failure, SupplierPaymentResult>> updatePayment(
    int supplierId,
    int voucherId,
    SupplierPaymentRequest request,
  );

  Future<Either<Failure, String?>> deletePayment(
    int supplierId,
    int voucherId,
  );
}

class SuppliersDataSourceImpl implements SuppliersDataSource {
  final GenericDataSource genericDataSource;

  SuppliersDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, SuppliersPage>> getSuppliers({
    required PageParams page,
    String search = '',
  }) => genericDataSource.sendRaw<SuppliersPage>(
    method: HttpMethod.get,
    endpoint: Endpoints.suppliers,
    queryParameters: {
      ...page.toJson(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
    },
    parse: (body) => SuppliersPage.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Supplier>> createSupplier(
    SupplierFormRequest request,
  ) => genericDataSource.sendRaw<Supplier>(
    method: HttpMethod.post,
    endpoint: Endpoints.suppliers,
    data: request.toJson(),
    parse: (body) => Supplier.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Supplier>> updateSupplier(
    int id,
    SupplierFormRequest request,
  ) => genericDataSource.sendRaw<Supplier>(
    method: HttpMethod.put,
    endpoint: Endpoints.supplier(id),
    data: request.toJson(),
    parse: (body) => Supplier.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> deleteSupplier(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.supplier(id),
        parse: TreasuryResponse.message,
      );

  @override
  Future<Either<Failure, SupplierStatement>> getStatement(
    int id, {
    SupplierStatementFilter filter = const SupplierStatementFilter(),
  }) => genericDataSource.sendRaw<SupplierStatement>(
    method: HttpMethod.get,
    endpoint: Endpoints.supplierStatement(id),
    queryParameters: filter.toQuery(),
    parse: (body) => SupplierStatement.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, SupplierPaymentResult>> createPayment(
    int supplierId,
    SupplierPaymentRequest request,
  ) => genericDataSource.sendRaw<SupplierPaymentResult>(
    method: HttpMethod.post,
    endpoint: Endpoints.supplierPayments(supplierId),
    data: request.toJson(),
    parse: (body) =>
        SupplierPaymentResult.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, SupplierPaymentResult>> updatePayment(
    int supplierId,
    int voucherId,
    SupplierPaymentRequest request,
  ) => genericDataSource.sendRaw<SupplierPaymentResult>(
    method: HttpMethod.put,
    endpoint: Endpoints.supplierPayment(supplierId, voucherId),
    data: request.toJson(),
    parse: (body) =>
        SupplierPaymentResult.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> deletePayment(
    int supplierId,
    int voucherId,
  ) => genericDataSource.sendRaw<String?>(
    method: HttpMethod.delete,
    endpoint: Endpoints.supplierPayment(supplierId, voucherId),
    parse: TreasuryResponse.message,
  );
}
