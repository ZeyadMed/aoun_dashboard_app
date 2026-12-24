import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/representative_model.dart';

/// Chip حالة المندوب: أخضر للنشط، برتقالي للي في إجازة، رمادي لغير النشط.
class RepresentativeStatusChip extends StatelessWidget {
  const RepresentativeStatusChip({super.key, required this.status});

  final RepresentativeStatus status;

  /// (لون النص، لون الخلفية).
  static (Color, Color) colorsOf(RepresentativeStatus status) =>
      switch (status) {
        RepresentativeStatus.active => (AppColors.success, AppColors.successLight),
        RepresentativeStatus.onLeave => (AppColors.warning, AppColors.warningLight),
        RepresentativeStatus.inactive =>
          (AppColors.textSecondary, AppColors.bgTertiary),
      };

  @override
  Widget build(BuildContext context) {
    final (color, background) = colorsOf(status);
    return AppChip(label: status.label, color: color, background: background);
  }
}

/// Chip نسبة العمولة: "عمولة 10%".
class CommissionRateChip extends StatelessWidget {
  const CommissionRateChip({super.key, required this.percent});

  final num percent;

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'representatives.commission_rate_chip'.tr(
        namedArgs: {'rate': AppFormat.percent(percent)},
      ),
      icon: Icons.percent,
      color: AppColors.mainAppColor,
      background: AppColors.mainLight,
    );
  }
}

/// Chip صلاحيات المندوب (للعرض بس).
class RepresentativePermissionChip extends StatelessWidget {
  const RepresentativePermissionChip({super.key, required this.permission});

  final RepresentativePermission permission;

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: permission.label,
      icon: Icons.verified_user_outlined,
      color: AppColors.info,
      background: AppColors.infoLight,
    );
  }
}

/// نجوم التقييم (0..5) للعرض بس.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 14});

  final int rating;

  /// قبل التحجيم بـ `.sp`.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'representatives.rating_semantics'.tr(
        namedArgs: {'rating': '$rating'},
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Icon(
              i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size.sp,
              color: i < rating ? AppColors.secondaryColor : AppColors.borderDark,
            ),
        ],
      ),
    );
  }
}

/// نجوم تفاعلية للتقييم (0..5). الضغط على نفس النجمة المختارة بيرجّعها 0.
class RatingInput extends StatelessWidget {
  const RatingInput({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i',
            visualDensity: VisualDensity.compact,
            onPressed: () => onChanged(value == i ? 0 : i),
            icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 30.sp,
              color:
                  i <= value ? AppColors.secondaryColor : AppColors.borderDark,
            ),
          ),
      ],
    );
  }
}

/// مربع رقم واحد (المبيعات، الربح، العمولة...).
class RepresentativeStatTile extends StatelessWidget {
  const RepresentativeStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.highlighted = false,
  });

  /// نصوص جاهزة.
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  /// خلفية ملونة للرقم المهم (المستحق).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.textPrimary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.mainLight : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: highlighted ? AppColors.mainAppColor : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: color),
          SizedBox(height: 6.h),
          // المبالغ الكبيرة بتصغر بدل ما تتقص أو تعمل overflow.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: AppTextTheme.body1Bold.copyWith(color: color),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}

/// شبكة مربعات بعدد أعمدة حسب المقاس، والارتفاع من المحتوى.
class RepresentativeStatGrid extends StatelessWidget {
  const RepresentativeStatGrid({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final columns =
        context.responsiveValue(smallMobile: 2, mobile: 3, tablet: 3);
    final spacing = 8.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}

/// لون الرقم: أحمر لو سالب.
Color signedColor(num value, {Color? positive}) =>
    value < 0 ? AppColors.error : (positive ?? AppColors.textPrimary);
