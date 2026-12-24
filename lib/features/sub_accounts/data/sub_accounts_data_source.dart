import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/sub_account_model.dart';
import '../models/sub_account_transfer_model.dart';
import '../models/sub_account_voucher_model.dart';

/// الحسابات الفرعية: الحسابات، وسنداتها (صرف/توريد مع خزنة)، والتحويلات
/// بينها.
///
/// - العرض `SubAccounts.View`، وأي تعديل `SubAccounts.FullAccess`.
/// - المندوب بيشوف حساباته هو بس، والسيرفر بيتجاهل `representativeId` منه.
///   لو مش مربوط بسجل مندوب، كله بيرجع 403.
/// - الردود بتتقري بـ [TreasuryResponse] (بالـ wrapper أو من غيره).
abstract interface class SubAccountsDataSource {
  /// البحث بجزء من الاسم أو الموبايل.
  Future<Either<Failure, PaginatedResponse<SubAccount>>> getSubAccounts({
    required PageParams page,
    String search = '',
    SubAccountsFilter filter = const SubAccountsFilter(),
  });

  /// 404 "الحساب الفرعي غير موجود.".
  Future<Either<Failure, SubAccount>> getSubAccount(int id);

  /// الحساب بيبدأ برصيد 0.
  Future<Either<Failure, SubAccount>> createSubAccount(
    SubAccountFormRequest request,
  );

  /// الرصيد مش بيتعدّل من هنا.
  Future<Either<Failure, SubAccount>> updateSubAccount(
    int id,
    SubAccountFormRequest request,
  );

  /// مسموح بس لو الرصيد صفر ومفيش سندات ولا تحويلات.
  Future<Either<Failure, String?>> deleteSubAccount(int id);

  /// الأحدث تاريخاً الأول. مفيش فلاتر.
  Future<Either<Failure, SubAccountStatement>> getStatement(
    int id, {
    required PageParams page,
  });

  /// `search` في اسم الحساب أو موبايله بس (مش رقم السند).
  Future<Either<Failure, PaginatedResponse<SubAccountVoucher>>> getVouchers({
    required PageParams page,
    String search = '',
    SubAccountVouchersFilter filter = const SubAccountVouchersFilter(),
  });

  /// [subAccountId] = id الحساب. الرد فيه `treasuryBalanceAfter`.
  Future<Either<Failure, SubAccountVoucher>> createVoucher(
    int subAccountId,
    SubAccountVoucherRequest request,
  );

  /// [voucherId] = id السند. 400 لو سند تحويل.
  Future<Either<Failure, SubAccountVoucher>> updateVoucher(
    int voucherId,
    SubAccountVoucherRequest request,
  );

  /// الرصيدين بيرجعوا والسند المقابل في الخزنة بيتحذف.
  Future<Either<Failure, String?>> deleteVoucher(int voucherId);

  /// الأحدث الأول. مفيش `search`.
  Future<Either<Failure, PaginatedResponse<SubAccountTransfer>>> getTransfers({
    required PageParams page,
    SubAccountTransfersFilter filter = const SubAccountTransfersFilter(),
  });

  Future<Either<Failure, String?>> createTransfer(
    SubAccountTransferRequest request,
  );

  Future<Either<Failure, String?>> updateTransfer(
    int id,
    SubAccountTransferRequest request,
  );

  /// الرصيدين بيرجعوا وسندات التحويل الاتنين بيتحذفوا.
  Future<Either<Failure, String?>> deleteTransfer(int id);
}

class SubAccountsDataSourceImpl implements SubAccountsDataSource {
  final GenericDataSource genericDataSource;

  SubAccountsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<SubAccount>>> getSubAccounts({
    required PageParams page,
    String search = '',
    SubAccountsFilter filter = const SubAccountsFilter(),
  }) => _page(Endpoints.subAccounts, {
    ...page.toJson(),
    if (search.trim().isNotEmpty) 'search': search.trim(),
    ...filter.toQuery(),
  }, SubAccount.fromJson);

  @override
  Future<Either<Failure, SubAccount>> getSubAccount(int id) =>
      _account(HttpMethod.get, Endpoints.subAccount(id));

  @override
  Future<Either<Failure, SubAccount>> createSubAccount(
    SubAccountFormRequest request,
  ) => _account(HttpMethod.post, Endpoints.subAccounts, data: request.toJson());

  @override
  Future<Either<Failure, SubAccount>> updateSubAccount(
    int id,
    SubAccountFormRequest request,
  ) => _account(
    HttpMethod.put,
    Endpoints.subAccount(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> deleteSubAccount(int id) =>
      _action(HttpMethod.delete, Endpoints.subAccount(id));

  @override
  Future<Either<Failure, SubAccountStatement>> getStatement(
    int id, {
    required PageParams page,
  }) => genericDataSource.sendRaw<SubAccountStatement>(
    method: HttpMethod.get,
    endpoint: Endpoints.subAccountStatement(id),
    queryParameters: page.toJson(),
    parse: (body) =>
        SubAccountStatement.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, PaginatedResponse<SubAccountVoucher>>> getVouchers({
    required PageParams page,
    String search = '',
    SubAccountVouchersFilter filter = const SubAccountVouchersFilter(),
  }) => _page(Endpoints.subAccountVouchers, {
    ...page.toJson(),
    if (search.trim().isNotEmpty) 'search': search.trim(),
    ...filter.toQuery(),
  }, SubAccountVoucher.fromJson);

  @override
  Future<Either<Failure, SubAccountVoucher>> createVoucher(
    int subAccountId,
    SubAccountVoucherRequest request,
  ) => _voucher(
    HttpMethod.post,
    Endpoints.subAccountVouchersOf(subAccountId),
    request,
  );

  @override
  Future<Either<Failure, SubAccountVoucher>> updateVoucher(
    int voucherId,
    SubAccountVoucherRequest request,
  ) =>
      _voucher(HttpMethod.put, Endpoints.subAccountVoucher(voucherId), request);

  @override
  Future<Either<Failure, String?>> deleteVoucher(int voucherId) =>
      _action(HttpMethod.delete, Endpoints.subAccountVoucher(voucherId));

  @override
  Future<Either<Failure, PaginatedResponse<SubAccountTransfer>>> getTransfers({
    required PageParams page,
    SubAccountTransfersFilter filter = const SubAccountTransfersFilter(),
  }) => _page(Endpoints.subAccountTransfers, {
    ...page.toJson(),
    ...filter.toQuery(),
  }, SubAccountTransfer.fromJson);

  @override
  Future<Either<Failure, String?>> createTransfer(
    SubAccountTransferRequest request,
  ) => _action(
    HttpMethod.post,
    Endpoints.subAccountTransfers,
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> updateTransfer(
    int id,
    SubAccountTransferRequest request,
  ) => _action(
    HttpMethod.put,
    Endpoints.subAccountTransfer(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> deleteTransfer(int id) =>
      _action(HttpMethod.delete, Endpoints.subAccountTransfer(id));

  Future<Either<Failure, SubAccount>> _account(
    HttpMethod method,
    String endpoint, {
    Map<String, dynamic>? data,
  }) => genericDataSource.sendRaw<SubAccount>(
    method: method,
    endpoint: endpoint,
    data: data,
    parse: (body) => SubAccount.fromJson(TreasuryResponse.object(body)),
  );

  Future<Either<Failure, SubAccountVoucher>> _voucher(
    HttpMethod method,
    String endpoint,
    SubAccountVoucherRequest request,
  ) => genericDataSource.sendRaw<SubAccountVoucher>(
    method: method,
    endpoint: endpoint,
    data: request.toJson(),
    parse: (body) => SubAccountVoucher.fromJson(TreasuryResponse.object(body)),
  );

  Future<Either<Failure, PaginatedResponse<T>>> _page<T>(
    String endpoint,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic> json) fromJson,
  ) => genericDataSource.sendRaw<PaginatedResponse<T>>(
    method: HttpMethod.get,
    endpoint: endpoint,
    queryParameters: query,
    parse: (body) =>
        PaginatedResponse<T>.fromJson(TreasuryResponse.unwrap(body), fromJson),
  );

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
