import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/classification_filter_chips.dart';
import '../../../../shared/period_filter_chip.dart';
import '../logic/company_statement_bloc.dart';

/// الكل / إيداعات / سحب / أرباح، والفترة، وإجمالي النوع المختار.
class CompanyStatementFilters extends StatelessWidget {
  const CompanyStatementFilters({super.key, this.statement});

  /// `null` أثناء التحميل.
  final CompanyStatement? statement;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CompanyStatementBloc>();
    final filter = bloc.filter;
    void change(CompanyStatementFilter value) =>
        bloc.add(ChangeReportFilterEvent<CompanyStatementFilter>(value));

    final statement = this.statement;
    final kind = filter.kind;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6.h,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            for (final option in [null, ...CompanyEntryKind.values])
              ShareholderChoiceChip(
                label: option?.label ?? 'common.all'.tr(),
                selected: kind == option,
                onTap: () => change(filter.withKind(option)),
              ),
            PeriodFilterChip(
              period: filter.period,
              onChanged: (period) => change(filter.withPeriod(period)),
            ),
          ],
        ),
        if (kind != null && statement != null)
          Text(
            'shareholders.company_kind_total'.tr(
              namedArgs: {
                'kind': kind.label,
                'amount': AppFormat.money(statement.totalOf(kind)),
                'count': '${statement.entries.count}',
              },
            ),
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
