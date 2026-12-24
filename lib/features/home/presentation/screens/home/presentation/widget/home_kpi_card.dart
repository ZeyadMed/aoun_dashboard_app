import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// لون الكارت حسب معنى الرقم.
enum KpiTone {
  normal,

  /// رقم سالب أو خسارة — النص أحمر.
  negative,

  /// إيرادات — خلفية خضرا خفيفة.
  positiveSoft,

  /// مصروفات — خلفية حمرا خفيفة.
  negativeSoft,

  /// تنبيه (متعثرين، نواقص) — خلفية برتقالي.
  warning,

  /// تنبيه إيجابي (منتظمين).
  success;

  Color get background => switch (this) {
        normal || negative => AppColors.bgSecondary,
        positiveSoft || success => AppColors.successLight,
        negativeSoft => AppColors.errorLight,
        warning => AppColors.warningLight,
      };

  Color get valueColor => switch (this) {
        normal => AppColors.textPrimary,
        negative || negativeSoft => AppColors.error,
        positiveSoft || success => AppColors.success,
        warning => AppColors.warning,
      };

  Color get iconColor => switch (this) {
        normal => AppColors.mainAppColor,
        _ => valueColor,
      };
}

/// بيانات كارت مؤشر واحد.
class KpiItem {
  const KpiItem({
    required this.icon,
    required this.title,
    required this.value,
    this.isMoney = true,
    this.subtitle,
    this.tone = KpiTone.normal,
  });

  final IconData icon;

  /// نص مترجم جاهز.
  final String title;
  final num value;

  /// `false` = عدد (عملاء، منتجات) من غير عملة.
  final bool isMoney;
  final String? subtitle;
  final KpiTone tone;

  /// الرقم مختصر للكارت ("850 ألف ج.م").
  String get compactValue =>
      isMoney ? AppFormat.compactMoney(value) : AppFormat.compact(value);

  /// الرقم كامل للـ BottomSheet ("850,000 ج.م").
  String get fullValue =>
      isMoney ? AppFormat.money(value) : AppFormat.integer(value);
}

/// بيعرض الرقم كامل في BottomSheet — الكروت بتعرضه مختصر.
Future<void> showKpiFullValue(BuildContext context, KpiItem item) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bgSecondary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSheetHeader(title: item.title),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.fullValue,
                  style: AppTextTheme.h1.copyWith(color: item.tone.valueColor),
                ),
              ),
            ),
            if (item.subtitle != null) ...[
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  item.subtitle!,
                  textAlign: TextAlign.center,
                  style: AppTextTheme.body2,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// كارت مؤشر في الـ Grid: أيقونة وعنوان، والرقم مختصر، وسطر صغير تحته.
class HomeKpiCard extends StatelessWidget {
  const HomeKpiCard({super.key, required this.item, this.width});

  /// ارتفاع الكارت محسوب من أحجام الخطوط نفسها، مش رقم ثابت بـ `.r`:
  /// على التابلت `.sp` بيكبر أكتر بكتير من `.r`، فأي ارتفاع ثابت كان
  /// بيعمل overflow. الـ Grid والشريط الأفقي بيستخدموه الاتنين.
  static double extent() {
    double lineHeight(TextStyle style, {double? fontSize}) =>
        (fontSize ?? style.fontSize ?? 14) * (style.height ?? 1.2);

    final title = lineHeight(AppTextTheme.caption) * 2;
    return 24.r + // padding
        2 + // border
        math.max(28.r, title) +
        lineHeight(AppTextTheme.h3) +
        2.r +
        lineHeight(AppTextTheme.caption, fontSize: 11.sp) +
        8.r; // مسافة الـ Spacer
  }

  final KpiItem item;

  /// للشريط الأفقي — في الـ Grid العرض بييجي من الـ delegate.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final tone = item.tone;

    return SizedBox(
      width: width,
      child: Material(
        color: tone.background,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: () => showKpiFullValue(context, item),
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: tone == KpiTone.normal || tone == KpiTone.negative
                    ? AppColors.border
                    : tone.valueColor.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28.r,
                      height: 28.r,
                      decoration: BoxDecoration(
                        color: tone.iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(item.icon, size: 16.sp, color: tone.iconColor),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    item.compactValue,
                    maxLines: 1,
                    style: AppTextTheme.h3.copyWith(color: tone.valueColor),
                  ),
                ),
                if (item.subtitle != null) ...[
                  SizedBox(height: 2.r),
                  Text(
                    item.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
