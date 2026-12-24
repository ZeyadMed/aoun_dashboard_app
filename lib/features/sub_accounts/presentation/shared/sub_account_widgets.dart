// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/sub_account_model.dart';

/// لون رصيد الحساب: أخضر لو موجب (الفلوس عنده)، أحمر لو سالب (له)،
/// رمادي لو صفر.
Color subAccountBalanceColor(num balance) => balance > 0
    ? AppColors.success
    : (balance < 0 ? AppColors.error : AppColors.textSecondary);

/// الرصيد بخط كبير وتحته "عنده" أو "له" (ولا حاجة لو صفر).
class SubAccountBalance extends StatelessWidget {
  const SubAccountBalance({
    super.key,
    required this.balance,
    this.style,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  final num balance;
  final TextStyle? style;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final color = subAccountBalanceColor(balance);
    final caption = balance > 0
        ? 'sub_accounts.has'.tr()
        : (balance < 0 ? 'sub_accounts.owed'.tr() : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppFormat.money(balance),
            maxLines: 1,
            // الإشارة قدام الرقم.
            textDirection: TextDirection.ltr,
            style: (style ?? AppTextTheme.h4).copyWith(color: color),
          ),
        ),
        if (caption != null)
          Text(
            caption,
            style: AppTextTheme.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// Chip باسم المالك — لون مختلف لو "الإدارة".
class SubAccountOwnerChip extends StatelessWidget {
  const SubAccountOwnerChip({super.key, required this.account});

  final SubAccount account;

  @override
  Widget build(BuildContext context) {
    final management = account.isManagement;
    return AppChip(
      label: account.ownerName,
      icon: management ? Icons.apartment_outlined : Icons.badge_outlined,
      color: management ? AppColors.mainAppColor : AppColors.accentTeal,
      background: management ? AppColors.mainLight : AppColors.tealLight,
    );
  }
}

/// Badge "تحويل" لسند من غير خزنة (طرف في تحويل بين حسابين).
class SubAccountTransferBadge extends StatelessWidget {
  const SubAccountTransferBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'sub_accounts.transfer_badge'.tr(),
      icon: Icons.swap_horiz_rounded,
      color: AppColors.violet,
      background: AppColors.violetLight,
    );
  }
}

/// سطر صغير ملوّن بأيقونة (شرح نوع السند، الـ Preview...).
class SubAccountInfoLine extends StatelessWidget {
  const SubAccountInfoLine({
    super.key,
    required this.icon,
    required this.text,
    this.color = AppColors.info,
  });

  final IconData icon;

  /// نص مترجم جاهز.
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: color),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
