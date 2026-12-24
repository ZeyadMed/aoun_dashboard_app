import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/capital_transaction_model.dart';
import '../models/shareholder_model.dart';
import '../models/statement_models.dart';

/// المساهمين: الملخص والقائمة والتفاصيل، والإضافة والتعديل والحذف، وحركات
/// رأس المال والرسملة، وكشف الحساب.
///
/// الردود بتتقري بـ [TreasuryResponse] عشان تقبل الشكلين (بالـ wrapper
/// `{statusCode, message, data}` أو من غيره).
abstract interface class ShareholdersDataSource {
  Future<Either<Failure, ShareholdersSummary>> getSummary();

  /// صف الشركة (`id = 0`) أول عنصر في الصفحة الأولى، لو البحث فاضي أو
  /// بيطابق "الشركة".
  Future<Either<Failure, PaginatedResponse<Shareholder>>> getShareholders({
    required PageParams page,
    String search = '',
  });

  /// 404 "المساهم غير موجود." (وكمان لـ `id = 0`).
  Future<Either<Failure, Shareholder>> getShareholder(int id);

  /// الخزنة بتزيد بالمبلغ وبيتعمل سند إيداع.
  Future<Either<Failure, Shareholder>> createShareholder(
    ShareholderFormRequest request,
  );

  /// مش بيغيّر رأس المال ولا الخزنة.
  Future<Either<Failure, Shareholder>> updateShareholder(
    int id,
    ShareholderFormRequest request,
  );

  Future<Either<Failure, String?>> deleteShareholder(int id);

  Future<Either<Failure, List<CapitalTreasury>>> getCapitalTreasuries();

  /// ⚠️ لو المساهم مش موجود بترجع صفحة فاضية، مش 404.
  Future<Either<Failure, PaginatedResponse<CapitalTransaction>>>
  getCapitalTransactions(
    int shareholderId, {
    required PageParams page,
    int? classificationId,
  });

  Future<Either<Failure, CapitalTransaction>> addCapitalTransaction(
    int shareholderId,
    CapitalMovementRequest request,
  );

  /// للإيداع والسحب بس — "العملية غير موجودة." لو رسملة.
  Future<Either<Failure, CapitalTransaction>> updateCapitalTransaction(
    int shareholderId,
    int transactionId,
    CapitalMovementRequest request,
  );

  Future<Either<Failure, String?>> deleteCapitalTransaction(
    int shareholderId,
    int transactionId,
  );

  /// بيرحّل كمان ربح الشركة المعلّق كله لرصيدها.
  Future<Either<Failure, CapitalTransaction>> capitalizeProfit(
    int shareholderId,
    CapitalizeProfitRequest request,
  );

  Future<Either<Failure, ShareholderStatement>> getStatement(
    int shareholderId, {
    required PageParams page,
    ShareholderStatementFilter filter = const ShareholderStatementFilter(),
  });
}

class ShareholdersDataSourceImpl implements ShareholdersDataSource {
  final GenericDataSource genericDataSource;

  ShareholdersDataSourceImpl(this.genericDataSource);

  static Map<String, dynamic> _search(String search) => {
    if (search.trim().isNotEmpty) 'search': search.trim(),
  };

  @override
  Future<Either<Failure, ShareholdersSummary>> getSummary() =>
      genericDataSource.sendRaw<ShareholdersSummary>(
        method: HttpMethod.get,
        endpoint: Endpoints.shareholdersSummary,
        parse: (body) =>
            ShareholdersSummary.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, PaginatedResponse<Shareholder>>> getShareholders({
    required PageParams page,
    String search = '',
  }) => genericDataSource.sendRaw<PaginatedResponse<Shareholder>>(
    method: HttpMethod.get,
    endpoint: Endpoints.shareholders,
    queryParameters: {...page.toJson(), ..._search(search)},
    parse: (body) => PaginatedResponse<Shareholder>.fromJson(
      TreasuryResponse.unwrap(body),
      Shareholder.fromJson,
    ),
  );

  @override
  Future<Either<Failure, Shareholder>> getShareholder(int id) =>
      genericDataSource.sendRaw<Shareholder>(
        method: HttpMethod.get,
        endpoint: Endpoints.shareholder(id),
        parse: (body) => Shareholder.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, Shareholder>> createShareholder(
    ShareholderFormRequest request,
  ) => genericDataSource.sendRaw<Shareholder>(
    method: HttpMethod.post,
    endpoint: Endpoints.shareholders,
    data: request.toCreateJson(),
    parse: (body) => Shareholder.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Shareholder>> updateShareholder(
    int id,
    ShareholderFormRequest request,
  ) => genericDataSource.sendRaw<Shareholder>(
    method: HttpMethod.put,
    endpoint: Endpoints.shareholder(id),
    data: request.toUpdateJson(),
    parse: (body) => Shareholder.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> deleteShareholder(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.shareholder(id),
        parse: TreasuryResponse.message,
      );

  @override
  Future<Either<Failure, List<CapitalTreasury>>> getCapitalTreasuries() =>
      genericDataSource.sendRaw<List<CapitalTreasury>>(
        method: HttpMethod.get,
        endpoint: Endpoints.shareholdersTreasuriesLookup,
        parse: (body) => TreasuryResponse.list(body, CapitalTreasury.fromJson),
      );

  @override
  Future<Either<Failure, PaginatedResponse<CapitalTransaction>>>
  getCapitalTransactions(
    int shareholderId, {
    required PageParams page,
    int? classificationId,
  }) => genericDataSource.sendRaw<PaginatedResponse<CapitalTransaction>>(
    method: HttpMethod.get,
    endpoint: Endpoints.shareholderCapitalTransactions(shareholderId),
    queryParameters: {...page.toJson(), 'classificationId': ?classificationId},
    parse: (body) => PaginatedResponse<CapitalTransaction>.fromJson(
      TreasuryResponse.unwrap(body),
      CapitalTransaction.fromJson,
    ),
  );

  @override
  Future<Either<Failure, CapitalTransaction>> addCapitalTransaction(
    int shareholderId,
    CapitalMovementRequest request,
  ) => genericDataSource.sendRaw<CapitalTransaction>(
    method: HttpMethod.post,
    endpoint: Endpoints.shareholderCapitalTransactions(shareholderId),
    data: request.toJson(),
    parse: (body) => CapitalTransaction.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, CapitalTransaction>> updateCapitalTransaction(
    int shareholderId,
    int transactionId,
    CapitalMovementRequest request,
  ) => genericDataSource.sendRaw<CapitalTransaction>(
    method: HttpMethod.put,
    endpoint: Endpoints.shareholderCapitalTransaction(
      shareholderId,
      transactionId,
    ),
    data: request.toJson(),
    parse: (body) => CapitalTransaction.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> deleteCapitalTransaction(
    int shareholderId,
    int transactionId,
  ) => genericDataSource.sendRaw<String?>(
    method: HttpMethod.delete,
    endpoint: Endpoints.shareholderCapitalTransaction(
      shareholderId,
      transactionId,
    ),
    parse: TreasuryResponse.message,
  );

  @override
  Future<Either<Failure, CapitalTransaction>> capitalizeProfit(
    int shareholderId,
    CapitalizeProfitRequest request,
  ) => genericDataSource.sendRaw<CapitalTransaction>(
    method: HttpMethod.post,
    endpoint: Endpoints.shareholderCapitalizeProfit(shareholderId),
    data: request.toJson(),
    parse: (body) => CapitalTransaction.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, ShareholderStatement>> getStatement(
    int shareholderId, {
    required PageParams page,
    ShareholderStatementFilter filter = const ShareholderStatementFilter(),
  }) => genericDataSource.sendRaw<ShareholderStatement>(
    method: HttpMethod.get,
    endpoint: Endpoints.shareholderStatement(shareholderId),
    queryParameters: {...page.toJson(), ...filter.toQuery()},
    parse: (body) =>
        ShareholderStatement.fromJson(TreasuryResponse.object(body)),
  );
}
