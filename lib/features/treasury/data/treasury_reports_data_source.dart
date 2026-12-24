import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../models/financial_separation_model.dart';
import '../models/monthly_profits_model.dart';
import 'treasury_response.dart';

/// تقارير الخزن: الأرباح الشهرية والفصل المالي.
abstract interface class TreasuryReportsDataSource {
  /// [representativeId]: للأدمن بس — مندوب معيّن، أو 0 للإدارة، أو `null`
  /// للكل. المندوب بيتفرض عليه نفسه (ولو بعت id تاني بياخد 403).
  Future<Either<Failure, MonthlyProfits>> getMonthlyProfits({
    required int year,
    int? representativeId,
  });

  /// 403 للمندوب.
  Future<Either<Failure, FinancialSeparation>> getFinancialSeparation();
}

class TreasuryReportsDataSourceImpl implements TreasuryReportsDataSource {
  final GenericDataSource genericDataSource;

  TreasuryReportsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, MonthlyProfits>> getMonthlyProfits({
    required int year,
    int? representativeId,
  }) => genericDataSource.sendRaw<MonthlyProfits>(
    method: HttpMethod.get,
    endpoint: Endpoints.monthlyProfits,
    queryParameters: {'year': year, 'representativeId': ?representativeId},
    parse: (body) => MonthlyProfits.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, FinancialSeparation>> getFinancialSeparation() =>
      genericDataSource.sendRaw<FinancialSeparation>(
        method: HttpMethod.get,
        endpoint: Endpoints.financialSeparation,
        parse: (body) =>
            FinancialSeparation.fromJson(TreasuryResponse.object(body)),
      );
}
