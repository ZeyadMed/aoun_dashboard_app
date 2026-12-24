import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'profits_common.dart';

/// ملخص السنة: Grid عمودين × 4 صفوف، وكل رقم عليه ℹ️.
class ProfitsSummaryGrid extends StatelessWidget {
  const ProfitsSummaryGrid({super.key, required this.summary});

  final ProfitsSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final tiles = <_SummaryTile>[
      _SummaryTile(
        'totalProfits',
        'profits.summary.total_profits',
        s.totalProfits,
      ),
      _SummaryTile(
        'distributedProfits',
        'profits.summary.distributed_profits',
        s.distributedProfits,
      ),
      _SummaryTile(
        'currentProfits',
        'profits.summary.current_profits',
        s.currentProfits,
      ),
      _SummaryTile(
        'pendingProfits',
        'profits.summary.pending_profits',
        s.pendingProfits,
      ),
      _SummaryTile(
        'collectedProfits',
        'profits.summary.collected_profits',
        s.collectedProfits,
      ),
      _SummaryTile(
        'directRevenues',
        'profits.summary.direct_revenues',
        s.directRevenues,
      ),
      _SummaryTile(
        'expenses',
        'profits.summary.expenses',
        s.expenses,
        positiveColor: AppColors.error,
      ),
      _SummaryTile(
        'netProfits',
        'profits.summary.net_profits',
        s.netProfits,
        highlighted: true,
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) SizedBox(height: 8.h),
          // نفس الارتفاع للاتنين في الصف، والارتفاع من المحتوى.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                SizedBox(width: 8.w),
                Expanded(child: tiles[i + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile(
    this.field,
    this.labelKey,
    this.value, {
    this.positiveColor,
    this.highlighted = false,
  });

  /// اسم الحقل جوه `summary`.
  final String field;
  final String labelKey;
  final num value;
  final Color? positiveColor;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final positiveColor = this.positiveColor ?? AppColors.textPrimary;
    final label = labelKey.tr();
    return ProfitsCard(
      highlighted: highlighted,
      padding: EdgeInsetsDirectional.fromSTEB(10.w, 8.h, 4.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                ),
              ),
              ProfitsInfoButton(field: 'summary.$field', fallbackTitle: label),
            ],
          ),
          const Spacer(),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsetsDirectional.only(end: 6.w),
            child: SignedMoneyText(
              value,
              positiveColor: highlighted
                  ? AppColors.mainAppColor
                  : positiveColor,
              style: AppTextTheme.body1Bold,
            ),
          ),
        ],
      ),
    );
  }
}
