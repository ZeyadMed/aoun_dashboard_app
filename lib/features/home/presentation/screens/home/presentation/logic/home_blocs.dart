import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/home_data_source.dart';
import '../../../../../models/due_installment_model.dart';
import '../../../../../models/home_summary_model.dart';
import '../../../../../models/profit_month_model.dart';
import '../../../../../models/top_client_model.dart';
import 'home_section_bloc.dart';

export 'home_section_bloc.dart';

/// القسم 1: كروت المؤشرات.
class HomeSummaryBloc extends HomeSectionBloc<HomeSummary> {
  final HomeDataSource _dataSource;

  HomeSummaryBloc(this._dataSource, super.changes);

  @override
  Future<Either<Failure, HomeSummary>> fetch() => _dataSource.getSummary();
}

/// القسم 2: رسم أرباح آخر 6 شهور.
class HomeProfitsChartBloc extends HomeSectionBloc<List<ProfitMonth>> {
  final HomeDataSource _dataSource;

  HomeProfitsChartBloc(this._dataSource, super.changes);

  @override
  Future<Either<Failure, List<ProfitMonth>>> fetch() =>
      _dataSource.getProfitsLast6Months();
}

/// القسم 3: أفضل 5 عملاء هذا الشهر.
class HomeTopClientsBloc extends HomeSectionBloc<List<TopClient>> {
  final HomeDataSource _dataSource;

  HomeTopClientsBloc(this._dataSource, super.changes);

  @override
  Future<Either<Failure, List<TopClient>>> fetch() =>
      _dataSource.getTopClients();
}

/// القسم 4: أول [previewCount] أقساط مستحقة هذا الأسبوع، و`count` بتاعها
/// هو إجمالي زرار "عرض الكل".
class HomeDueInstallmentsBloc
    extends HomeSectionBloc<PaginatedResponse<DueInstallment>> {
  static const int previewCount = 5;

  final HomeDataSource _dataSource;

  HomeDueInstallmentsBloc(this._dataSource, super.changes);

  @override
  Future<Either<Failure, PaginatedResponse<DueInstallment>>> fetch() =>
      _dataSource.getDueThisWeek(
        page: const PageParams(pageSize: previewCount),
      );
}
