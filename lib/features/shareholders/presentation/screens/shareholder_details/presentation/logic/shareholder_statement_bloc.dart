import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/shareholders_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/logic/paged_report_bloc.dart';

export '../../../../shared/logic/paged_report_bloc.dart';

typedef ShareholderStatementState = BaseReportState<ShareholderStatement>;

/// كشف حساب المساهم بفلاتر الفترة والنوع والتصنيف.
class ShareholderStatementBloc
    extends PagedReportBloc<ShareholderStatement, ShareholderStatementFilter> {
  final ShareholdersDataSource _dataSource;
  final int shareholderId;

  ShareholderStatementBloc(
    this._dataSource,
    ShareholderChangeNotifier changes, {
    required this.shareholderId,
  }) : super(
         initialFilter: const ShareholderStatementFilter(),
         refreshOn: changes.figures,
       );

  @override
  Future<Either<Failure, ShareholderStatement>> fetch(
    PageParams page,
    ShareholderStatementFilter filter,
  ) => _dataSource.getStatement(shareholderId, page: page, filter: filter);

  @override
  PaginatedResponse<Object?> pageOf(ShareholderStatement report) =>
      report.entries;

  @override
  ShareholderStatement append(
    ShareholderStatement current,
    ShareholderStatement next,
  ) => current.copyWith(
    entries: current.entries.appended(next.entries, keyOf: (e) => e.key),
  );
}
