import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../auth/presentation/shared/impersonation_scope.dart';
import '../../../../../models/representative_model.dart';
import '../logic/representative_actions_bloc.dart';
import 'delete_representative_dialog.dart';
import 'representative_details_header.dart';

enum _MenuAction { edit, statement, impersonate, delete }

/// قايمة (⋮): تعديل، كشف الحساب الكامل، دخول بحسابه، حذف.
class RepresentativeDetailsMenu extends StatelessWidget {
  const RepresentativeDetailsMenu({super.key, required this.representative});

  final Representative representative;

  Future<void> _onSelected(BuildContext context, _MenuAction action) async {
    final rep = representative;
    switch (action) {
      case _MenuAction.edit:
        await context.push(
          AppRouter.representativeEditPath(rep.id),
          extra: rep,
        );

      case _MenuAction.statement:
        await context.push(AppRouter.representativeStatementPath(rep.id));

      case _MenuAction.impersonate:
        await ImpersonationScope.start(
          context,
          userId: rep.appUser!.id,
          name: rep.fullName,
        );

      case _MenuAction.delete:
        final bloc = context.read<RepresentativeActionsBloc>();
        final choice =
            await DeleteRepresentativeDialog.show(context, name: rep.fullName);
        if (!context.mounted) return;
        switch (choice) {
          case DeleteRepresentativeChoice.delete:
            bloc.add(DeleteRepresentativeEvent(rep.id));
          case DeleteRepresentativeChoice.deactivate:
            await context.push(
              AppRouter.representativeEditPath(rep.id, deactivate: true),
              extra: rep,
            );
          case null:
            break;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RepresentativeActionsBloc, RepresentativeActionsState>(
      buildWhen: (p, c) =>
          (p.status == Status.loading) != (c.status == Status.loading),
      builder: (context, state) {
        if (state.status == Status.loading) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: SizedBox(
              width: 20.r,
              height: 20.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        return PopupMenuButton<_MenuAction>(
          icon: Icon(Icons.more_vert, size: 24.sp),
          constraints: BoxConstraints(minWidth: 112.r, maxWidth: 280.r),
          onSelected: (action) => _onSelected(context, action),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          itemBuilder: (_) => [
            _item(_MenuAction.edit, Icons.edit_outlined, 'common.edit'.tr()),
            _item(
              _MenuAction.statement,
              Icons.request_quote_outlined,
              'representatives.statement_title'.tr(),
            ),
            if (RepresentativeDetailsHeader.canImpersonate(representative))
              _item(
                _MenuAction.impersonate,
                Icons.login_rounded,
                'auth.impersonate'.tr(),
              ),
            const PopupMenuDivider(),
            _item(
              _MenuAction.delete,
              Icons.delete_outline,
              'representatives.delete'.tr(),
              color: AppColors.error,
            ),
          ],
        );
      },
    );
  }

  PopupMenuItem<_MenuAction> _item(
    _MenuAction value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    color ??= AppColors.textPrimary;
    return PopupMenuItem<_MenuAction>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: color),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
