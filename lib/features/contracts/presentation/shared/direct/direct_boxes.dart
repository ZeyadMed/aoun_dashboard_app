import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// صندوق بـ border على الجنب (inline-start) بلون الـ primary — الـ summary
/// والـ note وكارت الفاتورة.
///
/// Flutter مبيرسمش border على جنب واحد مع radius، فالخط ده عنصر جوه
/// الـ Row (أول عنصر = اليمين في RTL).
class DirectAccentBox extends StatelessWidget {
  const DirectAccentBox({
    super.key,
    required this.child,
    this.color,
    this.outlined = false,
    this.padding,
  });

  final Widget child;

  /// `null` = `bgTertiary`.
  final Color? color;

  /// border خفيف حوالين الصندوق كله (كارت الفاتورة).
  final bool outlined;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(8.r),
        border: outlined ? Border.all(color: AppColors.border) : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: AppColors.mainAppColor),
            Expanded(
              child: Padding(
                padding:
                    padding ??
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// صندوق الملخص: عنوان صغير وصفوف `space-between`.
class DirectSummaryBox extends StatelessWidget {
  const DirectSummaryBox({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    return DirectAccentBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6.h,
        children: [
          if (title != null)
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.textHint,
                fontWeight: FontWeight.w700,
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// صف في [DirectSummaryBox].
class DirectSummaryRow extends StatelessWidget {
  const DirectSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
    this.divider = false,
    this.ltrValue = false,
    this.weight,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  /// خط فاصل فوق الصف (الإجمالي).
  final bool divider;
  final bool ltrValue;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) {
    final style = AppTextTheme.caption.copyWith(
      fontSize: 13.sp,
      color: color ?? AppColors.textPrimary,
      fontWeight: weight ?? (bold ? FontWeight.w600 : FontWeight.w400),
    );

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              color: color ?? AppColors.textSecondary,
              fontWeight: weight ?? (bold ? FontWeight.w600 : FontWeight.w400),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Flexible(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            textDirection: ltrValue ? TextDirection.ltr : null,
            style: style,
          ),
        ),
      ],
    );

    if (!divider) return row;
    return Container(
      padding: EdgeInsets.only(top: 6.h),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: row,
    );
  }
}

/// badge صغير ("تلقائي" / "مخصص").
class DirectBadge extends StatelessWidget {
  const DirectBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: AppTextTheme.caption.copyWith(
          fontSize: 10.sp,
          color: AppColors.textHint,
        ),
      ),
    );
  }
}

/// زرار الفاتورة البرتقالي (gradient + shadow) زي الداشبورد.
class DirectInvoiceButton extends StatelessWidget {
  const DirectInvoiceButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.6 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.invoiceGradient,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: const [
            BoxShadow(
              color: AppColors.invoiceShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextTheme.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// زرار outline صغير (أحمر للخطر، أو primary لـ "+ إضافة صنف").
class DirectOutlineButton extends StatelessWidget {
  const DirectOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
