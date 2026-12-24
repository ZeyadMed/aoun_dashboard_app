part of '../widgets.dart';

/// بتعرض [child] بس لو [allowed] = true، وغير كده بتعرض [fallback]
/// أو مساحة فاضية.
///
/// استخدمها بدل `if` متكرر في الشاشات:
/// ```dart
/// PermissionGuard(
///   allowed: getIt<PermissionsService>().canManageClients,
///   child: FloatingActionButton(...),
/// )
/// ```
class PermissionGuard extends StatelessWidget {
  const PermissionGuard({
    super.key,
    required this.allowed,
    required this.child,
    this.fallback,
  });

  final bool allowed;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    if (allowed) return child;
    return fallback ?? const SizedBox.shrink();
  }
}

/// شاشة "مفيش صلاحية" — بتتعرض مكان محتوى الشاشة لو المستخدم مش مسموح له.
class NoPermissionView extends StatelessWidget {
  const NoPermissionView({super.key, this.message});

  /// رسالة مخصصة، والافتراضي `common.no_permission`.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 48.sp, color: AppColors.textHint),
            SizedBox(height: 16.h),
            Text(
              message ?? 'common.no_permission'.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
