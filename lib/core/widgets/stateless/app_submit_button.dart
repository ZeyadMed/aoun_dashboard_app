part of '../widgets.dart';

/// زرار الحفظ/التأكيد بنفس شكل `LoginSubmitButton`، مع حالة تحميل.
class AppSubmitButton extends StatelessWidget {
  const AppSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.mainAppColor;
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: color,
        minimumSize: Size(double.infinity, 52.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
      child: loading
          ? LoadingButton(color: Colors.white, size: 32.sp)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20.sp, color: Colors.white),
                  SizedBox(width: 8.w),
                ],
                Flexible(
                  // بيصغر لو طويل بدل ما "حفظ..." تتقص.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: AppTextTheme.button,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
