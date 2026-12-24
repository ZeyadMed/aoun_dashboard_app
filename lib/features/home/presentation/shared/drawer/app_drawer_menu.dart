import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/permissions/permissions.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/session/session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/common_widget/loading_button.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../auth/presentation/shared/logic/logout_bloc.dart';
import 'app_drawer_items.dart';

/// محتوى المنيو: بيانات المستخدم، والعناصر، وتسجيل الخروج.
///
/// كل جزء بيدخل بـ fade + slide في فترة ([Interval]) متأخرة شوية عن اللي
/// قبله، ومربوط بنفس [animation] — فالقفل بيعمل نفس الحركة بالعكس.
class AppDrawerMenu extends StatelessWidget {
  const AppDrawerMenu({
    super.key,
    required this.animation,
    required this.width,
    required this.onClose,
  });

  final Animation<double> animation;
  final double width;
  final Future<void> Function() onClose;

  Future<void> _navigate(BuildContext context, String route) async {
    await onClose();
    if (!context.mounted || route == AppRouter.home) return;
    await context.push(route);
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'auth.logout_title'.tr(),
      message: 'auth.logout_body'.tr(),
      confirmLabel: 'auth.logout'.tr(),
    );
    if (confirmed && context.mounted) {
      context.read<LogoutBloc>().add(const LogoutEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = AppDrawerItem.visibleFor(getIt<PermissionsService>());

    return BlocProvider<LogoutBloc>(
      create: (_) => getIt<LogoutBloc>(),
      child: BlocListener<LogoutBloc, BaseState<void>>(
        listenWhen: (p, c) => p.status != c.status && c.status == Status.success,
        listener: (context, _) => context.go(AppRouter.login),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
          child: SafeArea(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: width,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Staggered(
                        animation: animation,
                        index: 0,
                        child: const _DrawerHeader(),
                      ),
                      SizedBox(height: 20.h),
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: items.length,
                          itemBuilder: (context, i) => _Staggered(
                            animation: animation,
                            index: i + 1,
                            child: _DrawerTile(
                              icon: items[i].icon,
                              label: items[i].labelKey.tr(),
                              selected: items[i].route == AppRouter.home,
                              onTap: () => _navigate(context, items[i].route),
                            ),
                          ),
                        ),
                      ),
                      _Staggered(
                        animation: animation,
                        index: items.length + 1,
                        child: BlocBuilder<LogoutBloc, BaseState<void>>(
                          builder: (context, state) => _DrawerTile(
                            icon: Icons.logout,
                            label: 'auth.logout'.tr(),
                            loading: state.status == Status.loading,
                            onTap: () => _logout(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// بيدخّل [child] بـ fade + slide من ناحية البداية، متأخر حسب [index].
class _Staggered extends StatelessWidget {
  const _Staggered({
    required this.animation,
    required this.index,
    required this.child,
  });

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (0.15 + index * 0.06).clamp(0.0, 0.7);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        final t = curved.value;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        // بيدخل من ناحية البداية (اليمين في RTL).
        final dx = (1 - t) * 40.w * (rtl ? 1 : -1);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(dx, 0), child: child),
        );
      },
    );
  }
}

/// اللوجو واسم المستخدم ودوره.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionManager>().current;
    final role = session?.role ?? '';
    final roleKey = 'auth.roles.$role';
    final roleLabel = roleKey.tr();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Image.asset('assets/svg/logo_app.png', fit: BoxFit.contain),
          ),
          SizedBox(height: 14.h),
          Text(
            session?.userName ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.h3.copyWith(color: AppColors.whiteColor),
          ),
          if ((session?.email ?? '').isNotEmpty)
            Text(
              session!.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.whiteColor.withValues(alpha: 0.75),
              ),
            ),
          if (role.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                // دور مش معروف بيتعرض زي ما السيرفر بعته.
                roleLabel == roleKey ? role : roleLabel,
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
      child: Material(
        color: selected
            ? AppColors.whiteColor.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: loading ? null : onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(icon, size: 22.sp, color: AppColors.whiteColor),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.whiteColor,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                if (loading)
                  SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: const LoadingButton(color: AppColors.whiteColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
