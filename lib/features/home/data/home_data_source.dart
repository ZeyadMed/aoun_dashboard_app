import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../models/due_installment_model.dart';
import '../models/home_summary_model.dart';
import '../models/profit_month_model.dart';
import '../models/top_client_model.dart';

/// أقسام الشاشة الرئيسية — كل قسم من endpoint مستقل.
///
/// مشتركة بين الشاشة الرئيسية وشاشة "كل الأقساط المستحقة هذا الأسبوع".
/// للمندوب السيرفر بيفلتر كل حاجة على عقوده تلقائياً من غير parameters.
abstract interface class HomeDataSource {
  Future<Either<Failure, HomeSummary>> getSummary();

  /// دايماً 6 شهور من الأقدم للأحدث.
  Future<Either<Failure, List<ProfitMonth>>> getProfitsLast6Months();

  /// بحد أقصى 5، مترتبين تنازلي بالمبلغ.
  Future<Either<Failure, List<TopClient>>> getTopClients();

  /// الأقساط اللي لسه متدفعتش بالكامل من الأحد للأحد الجاي، تصاعدي
  /// بتاريخ الاستحقاق.
  Future<Either<Failure, PaginatedResponse<DueInstallment>>>
      getDueThisWeek({required PageParams page});
}

class HomeDataSourceImpl implements HomeDataSource {
  final GenericDataSource genericDataSource;

  HomeDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, HomeSummary>> getSummary() async {
    final result = await genericDataSource.fetchResult<HomeSummary>(
      endpoint: Endpoints.homeSummary,
      fromJson: (json) => json is Map
          ? HomeSummary.fromJson(Map<String, dynamic>.from(json))
          : const HomeSummary(),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, List<ProfitMonth>>> getProfitsLast6Months() async {
    final result = await genericDataSource.fetchData<ProfitMonth>(
      endpoint: Endpoints.profitsLast6Months,
      fromJson: (json) =>
          ProfitMonth.fromJson(Map<String, dynamic>.from(json as Map)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, List<TopClient>>> getTopClients() async {
    final result = await genericDataSource.fetchData<TopClient>(
      endpoint: Endpoints.topClientsThisMonth,
      fromJson: (json) =>
          TopClient.fromJson(Map<String, dynamic>.from(json as Map)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, PaginatedResponse<DueInstallment>>> getDueThisWeek({
    required PageParams page,
  }) async {
    final result = await genericDataSource
        .fetchResult<PaginatedResponse<DueInstallment>>(
      endpoint: Endpoints.installmentsDueThisWeek,
      queryParameters: page.toJson(),
      fromJson: (json) => PaginatedResponse<DueInstallment>.fromJson(
        json,
        DueInstallment.fromJson,
      ),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
