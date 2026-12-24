part of '../widgets.dart';

/// حالة فاضية: أيقونة وعنوان ووصف، وزرار اختياري.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      // `SingleChildScrollView` عشان لو المساحة قلّت (كيبورد مفتوح أو شاشة
      // قصيرة) المحتوى يسكرول بدل ما يعمل overflow. ومن غير LayoutBuilder
      // عشان يشتغل جوه `SliverFillRemaining` (بيسأل عن الـ intrinsic height).
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: const BoxDecoration(
                color: AppColors.mainLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36.sp, color: AppColors.mainAppColor),
            ),
            SizedBox(height: 16.h),
            Text(title, textAlign: TextAlign.center, style: AppTextTheme.h4),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption,
            ),
            if (action != null) ...[SizedBox(height: 20.h), action!],
          ],
        ),
      ),
    );
  }
}

/// حالة خطأ مع زرار إعادة المحاولة.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      // نفس سبب [AppEmptyView]: يسكرول لو المساحة قلّت.
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48.sp, color: AppColors.error),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 20.h),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: Icon(Icons.refresh, size: 18.sp),
                label: Text('common.retry'.tr()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// كروت رمادية بتتعرض مكان الليستة أثناء التحميل الأول.
class AppLoadingListView extends StatelessWidget {
  const AppLoadingListView({super.key, this.itemCount = 6, this.height = 150});

  final int itemCount;
  final double height;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 16.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (_, _) => Container(
        height: height.h,
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }
}

/// مؤشر التحميل اللي بيظهر في آخر الليستة أثناء جلب صفحة جديدة.
class LoadMoreIndicator extends StatelessWidget {
  const LoadMoreIndicator({super.key, this.failed = false, this.onRetry});

  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(
        child: failed
            ? TextButton.icon(
                onPressed: onRetry,
                icon: Icon(Icons.refresh, size: 16.sp),
                label: Text(
                  'common.load_more_failed'.tr(),
                  style: AppTextTheme.caption,
                ),
              )
            : SizedBox(
                width: 24.r,
                height: 24.r,
                child: const CircularProgressIndicator.adaptive(),
              ),
      ),
    );
  }
}
