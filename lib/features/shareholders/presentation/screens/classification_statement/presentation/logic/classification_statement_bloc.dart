import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/capital_classifications_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/logic/paged_report_bloc.dart';

export '../../../../shared/logic/paged_report_bloc.dart';

typedef ClassificationStatementState = BaseReportState<ClassificationStatement>;

/// كشف حساب تصنيف بفلتر الفترة.
class ClassificationStatementBloc
    extends PagedReportBloc<ClassificationStatement, StatementPeriod> {
  final CapitalClassificationsDataSource _dataSource;
  final int classificationId;

  ClassificationStatementBloc(
    this._dataSource,
    ShareholderChangeNotifier changes, {
    required this.classificationId,
  }) : super(
         initialFilter: const StatementPeriod(),
         refreshOn: changes.changes,
       );

  @override
  Future<Either<Failure, ClassificationStatement>> fetch(
    PageParams page,
    StatementPeriod filter,
  ) => _dataSource.getStatement(classificationId, page: page, period: filter);

  @override
  PaginatedResponse<Object?> pageOf(ClassificationStatement report) =>
      report.entries;

  @override
  ClassificationStatement append(
    ClassificationStatement current,
    ClassificationStatement next,
  ) => current.copyWith(
    entries: current.entries.appended(
      next.entries,
      keyOf: (e) => '${e.type.apiValue}-${e.id}',
    ),
  );
}
