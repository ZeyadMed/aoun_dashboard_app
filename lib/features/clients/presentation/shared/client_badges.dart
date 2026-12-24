import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Badge تقييم العميل (A / B / C / D)، و"جديد" للعميل اللي ملهوش عقود.
///
/// الـ Chip الأساسية (`AppChip`) و`ContractStatusChip` في core/widgets.
class ClientRatingBadge extends StatelessWidget {
  const ClientRatingBadge({super.key, required this.rating});

  final ClientRating rating;

  /// لون كل تقييم: أخضر للمنتظم ولحد أحمر للمتعثر.
  (Color, Color) get _colors => switch (rating) {
        ClientRating.a => (AppColors.success, AppColors.successLight),
        ClientRating.b => (AppColors.info, AppColors.infoLight),
        ClientRating.c => (AppColors.warning, AppColors.warningLight),
        ClientRating.d => (AppColors.error, AppColors.errorLight),
        ClientRating.none => (AppColors.textSecondary, AppColors.bgTertiary),
      };

  @override
  Widget build(BuildContext context) {
    final (color, background) = _colors;

    // العميل اللي ملهوش عقود بياخد كلمة "جديد" بدل حرف.
    if (rating == ClientRating.none) {
      return AppChip(
        label: rating.badgeText,
        color: color,
        background: background,
      );
    }

    return Container(
      width: 22.r,
      height: 22.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        rating.badgeText,
        style: AppTextTheme.caption.copyWith(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Chip حالة العميل (منتظم / متأخر / جديد).
class ClientStatusChip extends StatelessWidget {
  const ClientStatusChip({super.key, required this.status});

  final ClientStatus status;

  (Color, Color) get _colors => switch (status) {
        ClientStatus.newClient => (AppColors.info, AppColors.infoLight),
        ClientStatus.onTrack => (AppColors.success, AppColors.successLight),
        ClientStatus.oneOverdue => (AppColors.warning, AppColors.warningLight),
        ClientStatus.multipleOverdue => (AppColors.error, AppColors.errorLight),
        ClientStatus.unknown => (AppColors.textSecondary, AppColors.bgTertiary),
      };

  @override
  Widget build(BuildContext context) {
    if (status == ClientStatus.unknown) return const SizedBox.shrink();

    final (color, background) = _colors;
    return AppChip(
      label: status.label,
      color: color,
      background: background,
    );
  }
}

/// Badge "معطّل" للعميل غير النشط.
class ClientInactiveBadge extends StatelessWidget {
  const ClientInactiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'clients.inactive'.tr(),
      color: AppColors.textSecondary,
      background: AppColors.bgTertiary,
      icon: Icons.block,
    );
  }
}
