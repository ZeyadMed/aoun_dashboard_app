import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/capital_transaction_model.dart';
import '../models/profit_settlement_model.dart';
import '../models/statement_models.dart';

/// توزيع الأرباح (معاينة، تسوية، رسملة الكل)، وسجل التسويات، وكشف أرباح
/// الشركة وحركات رصيدها.
abstract interface class ShareholderProfitsDataSource {
  /// 404 "خزنة الأرباح غير موجودة.".
  Future<Either<Failure, ProfitSettlementPreview>> getPreview({
    required PageParams page,
    String search = '',
  });

  /// 400 "لا توجد أرباح مستحقة للتوزيع.".
  Future<Either<Failure, ProfitSettlement>> runSettlement(
    ProfitRunRequest request,
  );

  /// 400 "لا توجد أرباح مستحقة لإضافتها إلى رأس المال.".
  Future<Either<Failure, ProfitSettlement>> capitalizeAll(
    ProfitRunRequest request,
  );

  Future<Either<Failure, PaginatedResponse<SettlementSummary>>> getSettlements({
    required PageParams page,
    String search = '',
  });

  /// 404 "تسوية الأرباح غير موجودة.".
  Future<Either<Failure, ProfitSettlement>> getSettlement(int id);

  Future<Either<Failure, CompanyStatement>> getCompanyStatement({
    required PageParams page,
    CompanyStatementFilter filter = const CompanyStatementFilter(),
  });

  /// فلوس حقيقية بتتحرك في الخزنة، و`treasuryId` مطلوب.
  Future<Either<Failure, CapitalTransaction>> addCompanyTransaction(
    CapitalMovementRequest request,
  );

  /// للحركات اللي `isEditable` بس.
  Future<Either<Failure, Object?>> updateCompanyTransaction(
    int transactionId,
    CompanyEntrySource source,
    CapitalMovementRequest request,
  );

  Future<Either<Failure, String?>> deleteCompanyTransaction(
    int transactionId,
    CompanyEntrySource source,
  );
}

class ShareholderProfitsDataSourceImpl implements ShareholderProfitsDataSource {
  final GenericDataSource genericDataSource;

  ShareholderProfitsDataSourceImpl(this.genericDataSource);

  static Map<String, dynamic> _search(String search) => {
    if (search.trim().isNotEmpty) 'search': search.trim(),
  };

  @override
  Future<Either<Failure, ProfitSettlementPreview>> getPreview({
    required PageParams page,
    String search = '',
  }) => genericDataSource.sendRaw<ProfitSettlementPreview>(
    method: HttpMethod.get,
    endpoint: Endpoints.profitSettlementPreview,
    queryParameters: {...page.toJson(), ..._search(search)},
    parse: (body) =>
        ProfitSettlementPreview.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, ProfitSettlement>> runSettlement(
    ProfitRunRequest request,
  ) => genericDataSource.sendRaw<ProfitSettlement>(
    method: HttpMethod.post,
    endpoint: Endpoints.profitSettlement,
    data: request.toSettlementJson(),
    parse: (body) =>
        ProfitSettlement.settlementFromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, ProfitSettlement>> capitalizeAll(
    ProfitRunRequest request,
  ) => genericDataSource.sendRaw<ProfitSettlement>(
    method: HttpMethod.post,
    endpoint: Endpoints.shareholdersCapitalizeAll,
    data: request.toCapitalizeAllJson(),
    parse: (body) =>
        ProfitSettlement.capitalizationFromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, PaginatedResponse<SettlementSummary>>> getSettlements({
    required PageParams page,
    String search = '',
  }) => genericDataSource.sendRaw<PaginatedResponse<SettlementSummary>>(
    method: HttpMethod.get,
    endpoint: Endpoints.profitSettlements,
    queryParameters: {...page.toJson(), ..._search(search)},
    parse: (body) => PaginatedResponse<SettlementSummary>.fromJson(
      TreasuryResponse.unwrap(body),
      SettlementSummary.fromJson,
    ),
  );

  @override
  Future<Either<Failure, ProfitSettlement>> getSettlement(int id) =>
      genericDataSource.sendRaw<ProfitSettlement>(
        method: HttpMethod.get,
        endpoint: Endpoints.profitSettlementDetails(id),
        parse: (body) =>
            ProfitSettlement.settlementFromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, CompanyStatement>> getCompanyStatement({
    required PageParams page,
    CompanyStatementFilter filter = const CompanyStatementFilter(),
  }) => genericDataSource.sendRaw<CompanyStatement>(
    method: HttpMethod.get,
    endpoint: Endpoints.companyProfitStatement,
    queryParameters: {...page.toJson(), ...filter.toQuery()},
    parse: (body) => CompanyStatement.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, CapitalTransaction>> addCompanyTransaction(
    CapitalMovementRequest request,
  ) => genericDataSource.sendRaw<CapitalTransaction>(
    method: HttpMethod.post,
    endpoint: Endpoints.companyBalanceTransactions,
    data: request.toJson(),
    parse: (body) => CapitalTransaction.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Object?>> updateCompanyTransaction(
    int transactionId,
    CompanyEntrySource source,
    CapitalMovementRequest request,
  ) => genericDataSource.sendRaw<Object?>(
    method: HttpMethod.put,
    endpoint: Endpoints.companyBalanceTransaction(transactionId),
    queryParameters: {'source': source.apiValue},
    data: request.toJson(),
    parse: TreasuryResponse.unwrap,
  );

  @override
  Future<Either<Failure, String?>> deleteCompanyTransaction(
    int transactionId,
    CompanyEntrySource source,
  ) => genericDataSource.sendRaw<String?>(
    method: HttpMethod.delete,
    endpoint: Endpoints.companyBalanceTransaction(transactionId),
    queryParameters: {'source': source.apiValue},
    parse: TreasuryResponse.message,
  );
}
