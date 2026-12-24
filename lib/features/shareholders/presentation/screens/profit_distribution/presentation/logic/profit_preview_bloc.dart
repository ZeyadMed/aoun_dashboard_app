import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/shareholder_profits_data_source.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../shared/logic/paged_report_bloc.dart';

export '../../../../shared/logic/paged_report_bloc.dart';

typedef ProfitPreviewState = BaseReportState<ProfitSettlementPreview>;

/// معاينة توزيع الأرباح. الفلتر = نص البحث (بيأثر على السطور بس)، وعليه
/// debounce 400ms.
class ProfitPreviewBloc
    extends PagedReportBloc<ProfitSettlementPreview, String> {
  final ShareholderProfitsDataSource _dataSource;

  ProfitPreviewBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(
        initialFilter: '',
        refreshOn: changes.figures,
        filterDebounce: const Duration(milliseconds: 400),
      );

  @override
  Future<Either<Failure, ProfitSettlementPreview>> fetch(
    PageParams page,
    String filter,
  ) => _dataSource.getPreview(page: page, search: filter.trim());

  @override
  PaginatedResponse<Object?> pageOf(ProfitSettlementPreview report) =>
      report.lines;

  @override
  ProfitSettlementPreview append(
    ProfitSettlementPreview current,
    ProfitSettlementPreview next,
  ) => current.copyWith(
    lines: current.lines.appended(next.lines, keyOf: (l) => l.shareholderId),
  );
}
