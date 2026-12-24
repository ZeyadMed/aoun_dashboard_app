part of '../widgets.dart';

/// مقبض السحب الصغير فوق أي BottomSheet.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColors.borderDark,
          borderRadius: BorderRadius.circular(2.r),
        ),
      ),
    );
  }
}

/// رأس الـ BottomSheet: المقبض، والعنوان، وزرار القفل.
///
/// [titleWidget] بدل [title] لو الرأس محتاج شكل خاص (رقم + اسم + تاريخ
/// مثلاً)، و[trailing] بيظهر قبل زرار القفل (Chip حالة، زرار مسح...).
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.trailing,
    this.showClose = true,
  }) : assert(title != null || titleWidget != null);

  /// نص مترجم جاهز.
  final String? title;
  final Widget? titleWidget;

  /// سطر صغير تحت العنوان (نص مترجم جاهز).
  final String? subtitle;
  final Widget? trailing;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 10.h, 8.w, 8.h),
      child: Column(
        children: [
          const AppSheetHandle(),
          SizedBox(height: 8.h),
          ConstrainedBox(
            // نفس ارتفاع زرار القفل، عشان العنوان ميتحركش من غيره.
            constraints: BoxConstraints(minHeight: 40.h),
            child: Row(
              children: [
                Expanded(child: titleWidget ?? _title()),
                ?trailing,
                if (showClose)
                  IconButton(
                    tooltip: 'common.close'.tr(),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 22.sp),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title() {
    final text = Text(
      title!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.h4,
    );
    if (subtitle == null) return text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        text,
        Text(
          subtitle!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption,
        ),
      ],
    );
  }
}
