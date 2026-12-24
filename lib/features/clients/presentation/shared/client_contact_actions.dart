import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// بتبني رسايل الواتساب ومتفتحش تطبيقات بنفسها.
abstract final class ClientReminder {
  const ClientReminder._();

  /// رسالة تذكير بالأقساط المتأخرة.
  ///
  /// المبالغ بتعدّي على [AppFormat.money] عشان الشكل يفضل زي باقي الشاشات.
  static String message({
    required String name,
    required int overdueCount,
    required num overdueAmount,
    required int delayDays,
  }) =>
      'clients.reminder_message'.tr(
        namedArgs: {
          'name': name,
          'count': '$overdueCount',
          'amount': AppFormat.money(overdueAmount),
          'days': '$delayDays',
        },
      );
}

/// زرار دائري صغير لأكشن تواصل واحد.
class ContactActionButton extends StatelessWidget {
  const ContactActionButton({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
    this.tooltip,
    this.size = 38,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size.r),
      child: Container(
        // `.r` للعناصر الدائرية عشان متكبرش الضعف على التابلت.
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: (size * 0.45).sp, color: color),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// صف أزرار التواصل: اتصال وواتساب، وموقع اختياري.
class ClientContactActions extends StatelessWidget {
  const ClientContactActions({
    super.key,
    required this.phoneNumber,
    this.whatsappNumber,
    this.address,
    this.whatsappMessage,
    this.onUnavailable,
    this.size = 38,
  });

  final String phoneNumber;

  /// لو مفيش رقم واتساب بنستخدم [phoneNumber].
  final String? whatsappNumber;
  final String? address;
  final String? whatsappMessage;

  /// بتتنادى لو التطبيق المطلوب مش متثبّت أو الرقم غلط.
  final VoidCallback? onUnavailable;

  final double size;

  Future<void> _run(Future<bool> Function() action) async {
    final ok = await action();
    if (!ok) onUnavailable?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasAddress = (address?.trim().isNotEmpty ?? false);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (phoneNumber.isNotEmpty)
          ContactActionButton(
            icon: Icons.phone,
            color: AppColors.info,
            background: AppColors.infoLight,
            tooltip: 'common.call'.tr(),
            size: size,
            onTap: () => _run(() => AppLauncher.call(phoneNumber)),
          ),
        if (phoneNumber.isNotEmpty) SizedBox(width: 8.w),
        ContactActionButton(
          icon: Icons.chat,
          color: AppColors.whatsapp,
          background: AppColors.whatsappLight,
          tooltip: 'common.whatsapp'.tr(),
          size: size,
          onTap: () => _run(
            () => AppLauncher.whatsapp(
              // الرقم المخصص للواتساب لو موجود، وغير كده رقم التليفون.
              (whatsappNumber?.trim().isNotEmpty ?? false)
                  ? whatsappNumber
                  : phoneNumber,
              message: whatsappMessage,
            ),
          ),
        ),
        if (hasAddress) ...[
          SizedBox(width: 8.w),
          ContactActionButton(
            icon: Icons.location_on_outlined,
            color: AppColors.secondaryColor,
            background: AppColors.secondaryLight,
            tooltip: 'common.location'.tr(),
            size: size,
            onTap: () => _run(() => AppLauncher.maps(address)),
          ),
        ],
      ],
    );
  }
}

/// زرار "تذكير" الممتلئ، بيظهر على كروت المتأخرين.
class ClientRemindButton extends StatelessWidget {
  const ClientRemindButton({
    super.key,
    required this.onTap,
    this.label,
  });

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.whatsappLight,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.whatsapp.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_active_outlined,
                size: 14.sp, color: AppColors.whatsapp),
            SizedBox(width: 6.w),
            Text(
              label ?? 'clients.remind'.tr(),
              style: AppTextTheme.caption.copyWith(
                color: AppColors.whatsapp,
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
