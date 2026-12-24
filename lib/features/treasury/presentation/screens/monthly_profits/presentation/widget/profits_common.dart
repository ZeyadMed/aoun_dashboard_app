import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/treasury_widgets.dart';
import '../logic/monthly_profits_bloc.dart';
import 'profits_explanation_sheet.dart';

/// عنوان قسم في شاشة الأرباح.
class ProfitsSectionTitle extends StatelessWidget {
  const ProfitsSectionTitle({super.key, required this.title, this.trailing});

  /// نص مترجم جاهز.
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 20.h, bottom: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.h4,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// زرار ℹ️ صغير بيفتح شرح الحقل [field] من `explanations`.
class ProfitsInfoButton extends StatelessWidget {
  const ProfitsInfoButton({
    super.key,
    required this.field,
    required this.fallbackTitle,
    this.color,
  });

  /// مسار الحقل بأسماء الـ JSON (`treasuries.profitsTreasury`).
  final String field;

  /// عنوان الـ sheet لو السيرفر مبعتش شرح (نص مترجم جاهز).
  final String fallbackTitle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.textHint;
    return InkResponse(
      radius: 18.r,
      onTap: () => ProfitsExplanationSheet.show(
        context,
        fallbackTitle: fallbackTitle,
        explanation: context.read<MonthlyProfitsBloc>().state.data?.explain(
          field,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(4.r),
        child: Semantics(
          label: 'profits.explain'.tr(),
          child: Icon(Icons.info_outline_rounded, size: 18.sp, color: color),
        ),
      ),
    );
  }
}

/// سطر: العنوان على البداية، والمبلغ على النهاية (أحمر لو سالب).
class ProfitsValueRow extends StatelessWidget {
  const ProfitsValueRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.positiveColor,
  });

  /// نص مترجم جاهز.
  final String label;
  final num value;
  final bool bold;
  final Color? positiveColor;

  @override
  Widget build(BuildContext context) {
    final positiveColor = this.positiveColor ?? AppColors.textPrimary;
    final style = bold ? AppTextTheme.body1Bold : AppTextTheme.body2;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: bold
                  ? AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700)
                  : AppTextTheme.caption,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            flex: 2,
            child: SignedMoneyText(
              value,
              positiveColor: positiveColor,
              alignment: AlignmentDirectional.centerEnd,
              style: style.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت أبيض بحدود — الأساس لأقسام الشاشة.
class ProfitsCard extends StatelessWidget {
  const ProfitsCard({
    super.key,
    required this.child,
    this.highlighted = false,
    this.padding,
  });

  final Widget child;

  /// خلفية ملونة (إجمالي السنة).
  final bool highlighted;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: highlighted ? AppColors.mainLight : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: highlighted ? AppColors.mainAppColor : AppColors.border,
        ),
      ),
      child: child,
    );
  }
}
