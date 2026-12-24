import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../models/voucher_model.dart';
import 'treasury_response.dart';

/// السندات: الليستة والتفاصيل والسند اليدوي وتعديل/حذف أي سند (بيمشي في
/// flow العملية الأصلية).
abstract interface class VouchersDataSource {
  Future<Either<Failure, PaginatedResponse<Voucher>>> getVouchers({
    required PageParams page,
    VouchersFilter filter = const VouchersFilter(),
  });

  /// 404 "السند غير موجود." — والمندوب بياخدها لو الخزنة مش مسموحة ليه.
  Future<Either<Failure, Voucher>> getVoucher(int id);

  /// 20 نتيجة بالكتير لكل نوع. [type] = `null` → كل الأنواع.
  Future<Either<Failure, List<VoucherParty>>> searchParties({
    String search = '',
    TreasuryPartyType? type,
  });

  /// تصنيفات رأس المال لسند المساهم (أول 50 بالبحث).
  Future<Either<Failure, List<CapitalClassification>>>
  getCapitalClassifications({String search = ''});

  Future<Either<Failure, String?>> createVoucher(VoucherCreateRequest request);

  Future<Either<Failure, String?>> updateVoucher(
    int id,
    VoucherUpdateRequest request,
  );

  Future<Either<Failure, String?>> deleteVoucher(int id);
}

class VouchersDataSourceImpl implements VouchersDataSource {
  final GenericDataSource genericDataSource;

  VouchersDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<Voucher>>> getVouchers({
    required PageParams page,
    VouchersFilter filter = const VouchersFilter(),
  }) => genericDataSource.sendRaw<PaginatedResponse<Voucher>>(
    method: HttpMethod.get,
    endpoint: Endpoints.vouchers,
    queryParameters: {...page.toJson(), ...filter.toQuery()},
    parse: (body) => PaginatedResponse<Voucher>.fromJson(
      TreasuryResponse.unwrap(body),
      Voucher.fromJson,
    ),
  );

  @override
  Future<Either<Failure, Voucher>> getVoucher(int id) =>
      genericDataSource.sendRaw<Voucher>(
        method: HttpMethod.get,
        endpoint: Endpoints.voucher(id),
        parse: (body) => Voucher.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, List<VoucherParty>>> searchParties({
    String search = '',
    TreasuryPartyType? type,
  }) => genericDataSource.sendRaw<List<VoucherParty>>(
    method: HttpMethod.get,
    endpoint: Endpoints.voucherParties,
    queryParameters: {
      if (search.trim().isNotEmpty) 'search': search.trim(),
      'type': ?type?.apiValue,
    },
    parse: (body) => TreasuryResponse.list(body, VoucherParty.fromJson),
  );

  @override
  Future<Either<Failure, List<CapitalClassification>>>
  getCapitalClassifications({String search = ''}) =>
      genericDataSource.sendRaw<List<CapitalClassification>>(
        method: HttpMethod.get,
        endpoint: Endpoints.capitalClassifications,
        queryParameters: {
          ...const PageParams(pageSize: 50).toJson(),
          if (search.trim().isNotEmpty) 'search': search.trim(),
        },
        parse: (body) => PaginatedResponse<CapitalClassification>.fromJson(
          TreasuryResponse.unwrap(body),
          CapitalClassification.fromJson,
        ).data,
      );

  @override
  Future<Either<Failure, String?>> createVoucher(
    VoucherCreateRequest request,
  ) => _action(HttpMethod.post, Endpoints.vouchers, data: request.toJson());

  @override
  Future<Either<Failure, String?>> updateVoucher(
    int id,
    VoucherUpdateRequest request,
  ) => _action(HttpMethod.put, Endpoints.voucher(id), data: request.toJson());

  @override
  Future<Either<Failure, String?>> deleteVoucher(int id) =>
      _action(HttpMethod.delete, Endpoints.voucher(id));

  Future<Either<Failure, String?>> _action(
    HttpMethod method,
    String endpoint, {
    Map<String, dynamic>? data,
  }) => genericDataSource.sendRaw<String?>(
    method: method,
    endpoint: endpoint,
    data: data,
    parse: TreasuryResponse.message,
  );
}
