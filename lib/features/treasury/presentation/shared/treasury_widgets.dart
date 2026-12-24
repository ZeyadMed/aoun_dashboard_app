// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/app_enums.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// لون أي رصيد أو مبلغ بإشارة: أخضر للموجب، أحمر للسالب.
Color treasurySignedColor(num value, {Color positive = AppColors.success}) =>
    value < 0 ? AppColors.error : positive;

/// (لون النص، لون الخلفية) لنوع السند: أخضر للقبض، أحمر للصرف.
(Color, Color) voucherTypeColors(VoucherType type) => switch (type) {
  VoucherType.receipt => (AppColors.success, AppColors.successLight),
  VoucherType.payment => (AppColors.error, AppColors.errorLight),
  VoucherType.unknown => (AppColors.textSecondary, AppColors.bgTertiary),
};

/// مبلغ بالعملة ولونه حسب الإشارة. المبالغ الكبيرة بتصغر بدل الـ overflow.
///
/// [showSign] بيحط `+` قدام الموجب (للحركات).
class SignedMoneyText extends StatelessWidget {
  const SignedMoneyText(
    this.value, {
    super.key,
    this.style,
    this.showSign = false,
    this.positiveColor = AppColors.success,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final num value;
  final TextStyle? style;
  final bool showSign;
  final Color positiveColor;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final text = AppFormat.money(value);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(
        showSign && value > 0 ? '+$text' : text,
        maxLines: 1,
        // الإشارة والأرقام من الشمال لليمين عشان `-` تفضل قدام الرقم.
        textDirection: TextDirection.ltr,
        style: (style ?? AppTextTheme.body1Bold).copyWith(
          color: treasurySignedColor(value, positive: positiveColor),
        ),
      ),
    );
  }
}

/// Chip نوع الخزنة: رئيسية / مندوب / بنك.
class TreasuryTypeChip extends StatelessWidget {
  const TreasuryTypeChip({super.key, required this.type});

  final TreasuryType type;

  @override
  Widget build(BuildContext context) {
    if (type == TreasuryType.unknown) return const SizedBox.shrink();
    final (color, background, icon) = switch (type) {
      TreasuryType.main => (
        AppColors.mainAppColor,
        AppColors.mainLight,
        Icons.account_balance_outlined,
      ),
      TreasuryType.subRepresentative => (
        AppColors.accentTeal,
        AppColors.tealLight,
        Icons.badge_outlined,
      ),
      TreasuryType.bank => (
        AppColors.info,
        AppColors.infoLight,
        Icons.account_balance,
      ),
      _ => (AppColors.warning, AppColors.warningLight, Icons.trending_up),
    };
    return AppChip(
      label: type.label,
      icon: icon,
      color: color,
      background: background,
    );
  }
}

/// Chip "متوقفة" للخزنة الموقوفة.
class TreasuryInactiveChip extends StatelessWidget {
  const TreasuryInactiveChip({super.key});

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'treasury_common.inactive'.tr(),
      icon: Icons.pause_circle_outline,
      color: AppColors.textSecondary,
      background: AppColors.bgTertiary,
    );
  }
}

/// Chip نوع السند: "قبض" أخضر، أو "صرف" أحمر.
class VoucherTypeChip extends StatelessWidget {
  const VoucherTypeChip({super.key, required this.type, this.label});

  final VoucherType type;

  /// نص السيرفر (`typeAr`) لو موجود، بدل الترجمة.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (color, background) = voucherTypeColors(type);
    return AppChip(
      label: label ?? type.label,
      icon: type.isReceipt ? Icons.south_west : Icons.north_east,
      color: color,
      background: background,
    );
  }
}

/// Chip مصدر الحركة (`referenceType`) بالاسم العربي.
class ReferenceTypeChip extends StatelessWidget {
  const ReferenceTypeChip({super.key, required this.type, this.label});

  final TreasuryReferenceType type;

  /// نص السيرفر (`referenceTypeAr`) لو موجود.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: label ?? type.label,
      color: AppColors.textSecondary,
      background: AppColors.bgTertiary,
    );
  }
}

/// رقم سند طويل مختصر ([short]) وجنبه زرار نسخ للرقم الكامل ([full]).
class VoucherNumberCopy extends StatelessWidget {
  const VoucherNumberCopy({super.key, required this.full, required this.short});

  final String full;
  final String short;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: full));
    if (context.mounted) {
      AppSnack.info(context, 'treasury_common.number_copied'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (full.isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: () => _copy(context),
      borderRadius: BorderRadius.circular(6.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              short,
              textDirection: TextDirection.ltr,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.copy_rounded,
              size: 14.sp,
              color: AppColors.mainAppColor,
            ),
          ],
        ),
      ),
    );
  }
}

/// سطر صغير: أيقونة ونص (اسم الخزنة، الطرف، التاريخ...).
class TreasuryInfoLine extends StatelessWidget {
  const TreasuryInfoLine({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: color ?? AppColors.textHint),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// بانر تحذير/معلومة (أصفر افتراضياً) — "الرصيد سيصبح بالسالب"،
/// "تُعدَّل من شاشتها الأصلية"، `editHint`...
class TreasuryBanner extends StatelessWidget {
  const TreasuryBanner({
    super.key,
    required this.message,
    this.icon = Icons.warning_amber_rounded,
    this.color = AppColors.warning,
    this.background = AppColors.warningLight,
  });

  /// نص مترجم جاهز.
  final String message;
  final IconData icon;
  final Color color;
  final Color background;

  /// بانر معلومة أزرق.
  const TreasuryBanner.info({super.key, required this.message})
    : icon = Icons.info_outline,
      color = AppColors.info,
      background = AppColors.infoLight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: color),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              message,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
