// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/session/session_manager.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../auth/presentation/shared/impersonation_scope.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../models/app_user_model.dart';
import '../logic/app_user_actions_bloc.dart';

enum _UserAction { edit, delete, impersonate }

/// كارت مستخدم: الإيميل والموبايل والدور، وقايمة تعديل/حذف.
///
/// حساب المندوب بيتعدّل ويتحذف من شاشة المناديب (عشان بياناته التانية)،
/// وليه "الدخول بحسابه".
class AppUserCard extends StatelessWidget {
  const AppUserCard({super.key, required this.user, required this.roleName});

  final AppUser user;

  /// الاسم العربي للدور.
  final String roleName;

  bool get _isMe => getIt<SessionManager>().current?.userId == user.id;

  Future<void> _onSelected(BuildContext context, _UserAction action) async {
    switch (action) {
      case _UserAction.edit:
        if (user.isRepresentative) {
          await context.push(AppRouter.representatives);
        } else {
          await context.push(AppRouter.appUserEditPath(user.id));
        }
      case _UserAction.delete:
        final bloc = context.read<AppUserActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'app_users.delete_title'.tr(),
          message: 'app_users.delete_body'.tr(namedArgs: {'email': user.email}),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) bloc.add(DeleteAppUserEvent(user.id));
      case _UserAction.impersonate:
        await ImpersonationScope.start(
          context,
          userId: user.id,
          name: user.email,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = user.phoneNumber;
    final isMe = _isMe;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 4.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClientAvatar(name: user.email, size: 42),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.body1Bold,
                ),
                if (phone != null && phone.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    phone,
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                    style: AppTextTheme.caption,
                  ),
                ],
                if (roleName.isNotEmpty) ...[
                  SizedBox(height: 6.h),
                  AppChip(
                    label: roleName,
                    color: user.isRepresentative
                        ? AppColors.info
                        : AppColors.mainAppColor,
                    background: user.isRepresentative
                        ? AppColors.infoLight
                        : AppColors.mainAppColor.withValues(alpha: 0.1),
                    icon: user.isRepresentative
                        ? Icons.badge_outlined
                        : Icons.shield_outlined,
                  ),
                ],
              ],
            ),
          ),
          if (!isMe)
            PopupMenuButton<_UserAction>(
              icon: Icon(Icons.more_vert, size: 22.sp),
              onSelected: (a) => _onSelected(context, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _UserAction.edit,
                  child: _MenuRow(
                    icon: Icons.edit_outlined,
                    label: (user.isRepresentative
                            ? 'app_users.edit_from_representatives'
                            : 'common.edit')
                        .tr(),
                  ),
                ),
                if (user.isRepresentative)
                  PopupMenuItem(
                    value: _UserAction.impersonate,
                    child: _MenuRow(
                      icon: Icons.login_rounded,
                      label: 'auth.impersonate'.tr(),
                    ),
                  ),
                if (!user.isRepresentative)
                  PopupMenuItem(
                    value: _UserAction.delete,
                    child: _MenuRow(
                      icon: Icons.delete_outline,
                      label: 'common.delete'.tr(),
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: color),
        SizedBox(width: 10.w),
        Text(label, style: AppTextTheme.body2.copyWith(color: color)),
      ],
    );
  }
}
