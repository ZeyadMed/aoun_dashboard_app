import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../suppliers/presentation/shared/supplier_filter_chip.dart';
import '../../models/statement_models.dart';

/// Chip الفترة في كشوف الحساب — بتفتح `showDateRangePicker`.
class PeriodFilterChip extends StatelessWidget {
  const PeriodFilterChip({
    super.key,
    required this.period,
    required this.onChanged,
  });

  final StatementPeriod period;
  final ValueChanged<StatementPeriod> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final from = period.from;
    final to = period.to;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
    );
    if (range == null) return;
    onChanged(StatementPeriod(from: range.start, to: range.end));
  }

  @override
  Widget build(BuildContext context) {
    return SupplierFilterChip(
      icon: Icons.date_range_outlined,
      active: period.isSet,
      label: period.isSet
          ? '${AppFormat.date(period.from)} - ${AppFormat.date(period.to)}'
          : 'shareholders.all_periods'.tr(),
      onTap: () => _pick(context),
      onClear: () => onChanged(const StatementPeriod()),
    );
  }
}
