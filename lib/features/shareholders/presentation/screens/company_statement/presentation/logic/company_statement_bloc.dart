import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/shareholder_profits_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/logic/paged_report_bloc.dart';

export '../../../../shared/logic/paged_report_bloc.dart';

typedef CompanyStatementState = BaseReportState<CompanyStatement>;

/// كشف حساب الشركة بفلتر الفترة ونوع الحركة.
class CompanyStatementBloc
    extends PagedReportBloc<CompanyStatement, CompanyStatementFilter> {
  final ShareholderProfitsDataSource _dataSource;

  CompanyStatementBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(
        initialFilter: const CompanyStatementFilter(),
        refreshOn: changes.figures,
      );

  @override
  Future<Either<Failure, CompanyStatement>> fetch(
    PageParams page,
    CompanyStatementFilter filter,
  ) => _dataSource.getCompanyStatement(page: page, filter: filter);

  @override
  PaginatedResponse<Object?> pageOf(CompanyStatement report) => report.entries;

  @override
  CompanyStatement append(CompanyStatement current, CompanyStatement next) =>
      current.copyWith(
        entries: current.entries.appended(
          next.entries,
          keyOf: (e) => '${e.source.apiValue}-${e.id}',
        ),
      );
}
