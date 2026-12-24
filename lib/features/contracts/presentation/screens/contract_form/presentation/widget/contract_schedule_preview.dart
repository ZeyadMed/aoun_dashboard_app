import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contract_calculator.dart';

/// معاينة جدول الأقساط قبل الحفظ. الجدول الطويل بيبدأ مقفول على أول
/// كام قسط.
class ContractSchedulePreview extends StatefulWidget {
  const ContractSchedulePreview({
    super.key,
    required this.schedule,
    this.highlightLast = false,
  });

  final List<InstallmentPreview> schedule;

  /// القسط الأخير مختلف (قيمة يدوية) — بيتلوّن عشان يبان.
  final bool highlightLast;

  @override
  State<ContractSchedulePreview> createState() =>
      _ContractSchedulePreviewState();
}

class _ContractSchedulePreviewState extends State<ContractSchedulePreview> {
  static const int _collapsedCount = 4;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    if (schedule.isEmpty) return const SizedBox.shrink();

    // لو هيستخبى قسط واحد بس، نعرض الكل أحسن من زرار.
    final collapsible = schedule.length > _collapsedCount + 1;
    final visible = collapsible && !_expanded
        ? schedule.take(_collapsedCount).toList()
        : schedule;

    return AppFormSection(
      title: 'contracts.schedule_preview'
          .tr(namedArgs: {'n': '${schedule.length}'}),
      icon: Icons.event_note_outlined,
      children: [
        Column(
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _ScheduleRow(
                installment: visible[i],
                highlighted: widget.highlightLast &&
                    visible[i].sequence == schedule.length,
              ),
            ],
          ],
        ),
        if (collapsible)
          TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              size: 20.sp,
              color: AppColors.mainAppColor,
            ),
            label: Text(
              _expanded
                  ? 'contracts.show_less'.tr()
                  : 'contracts.show_all'
                      .tr(namedArgs: {'n': '${schedule.length}'}),
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.installment, required this.highlighted});

  final InstallmentPreview installment;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.warning : AppColors.textPrimary;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 28.r,
            height: 28.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: highlighted ? AppColors.warningLight : AppColors.bgTertiary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${installment.sequence}',
              style: AppTextTheme.text9.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              AppFormat.date(installment.dueDate),
              maxLines: 1,
              style: AppTextTheme.caption.copyWith(color: color),
            ),
          ),
          Text(
            AppFormat.money(installment.amount),
            maxLines: 1,
            style: AppTextTheme.caption.copyWith(
              color: installment.amount < 0 ? AppColors.error : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
