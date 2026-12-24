import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../models/statement_models.dart';
import '../../../../shared/classification_filter_chips.dart';
import '../../../../shared/period_filter_chip.dart';
import '../logic/shareholder_statement_bloc.dart';

/// فلاتر كشف المساهم: الفترة، و Chips الأنواع، والتصنيف.
///
/// الإجماليات بتتأثر بالفترة بس — النوع والتصنيف بيفلتروا الحركات.
class StatementFilters extends StatelessWidget {
  const StatementFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShareholderStatementBloc, ShareholderStatementState>(
      buildWhen: (p, c) => p.metadata['filter'] != c.metadata['filter'],
      builder: (context, _) {
        final bloc = context.read<ShareholderStatementBloc>();
        final filter = bloc.filter;
        void apply(ShareholderStatementFilter f) =>
            bloc.add(ChangeReportFilterEvent<ShareholderStatementFilter>(f));

        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8.h,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PeriodFilterChip(
                  period: filter.period,
                  onChanged: (p) => apply(filter.copyWith(period: p)),
                ),
              ),
              SizedBox(
                height: 40.h,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _TypeChip(
                      label: 'common.all'.tr(),
                      selected: filter.type == null,
                      onTap: () => apply(filter.copyWith(type: () => null)),
                    ),
                    for (final type in ShareholderEntryType.filters)
                      _TypeChip(
                        label: type.label,
                        selected: filter.type == type,
                        onTap: () => apply(filter.copyWith(type: () => type)),
                      ),
                  ],
                ),
              ),
              ClassificationFilterChips(
                selectedId: filter.classificationId,
                onSelected: (id) =>
                    apply(filter.copyWith(classificationId: () => id)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: ShareholderChoiceChip(
        label: label,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}
