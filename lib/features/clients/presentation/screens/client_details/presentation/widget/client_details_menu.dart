import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/client_details_model.dart';
import '../logic/client_actions_bloc.dart';
import 'change_password_sheet.dart';
import 'delete_client_dialog.dart';

enum _MenuAction { edit, changePassword, toggleActive, delete }

/// قايمة (⋮) أكشنز العميل — الشاشة بتعرضها بس مع `Clients.FullAccess`.
///
/// أثناء تنفيذ أي أكشن بيظهر مؤشر تحميل مكانها، عشان المستخدم ميبعتش
/// أكشن تاني قبل ما الأول يخلص.
class ClientDetailsMenu extends StatelessWidget {
  const ClientDetailsMenu({super.key, required this.client});

  final ClientDetails client;

  Future<void> _onSelected(BuildContext context, _MenuAction action) async {
    final bloc = context.read<ClientActionsBloc>();

    switch (action) {
      case _MenuAction.edit:
        // البيانات الكاملة بتتبعت للفورم عشان "ابعت كل الحقول بقيمها
        // الحالية" — أي حقل اختياري مش متبعت بيتمسح على السيرفر.
        await context.push(AppRouter.clientEditPath(client.id), extra: client);

      case _MenuAction.changePassword:
        await ChangePasswordSheet.show(context, clientId: client.id);

      case _MenuAction.toggleActive:
        bloc.add(ToggleClientActiveEvent(client.id));

      case _MenuAction.delete:
        final confirmed =
            await DeleteClientDialog.show(context, name: client.fullName);
        if (confirmed) bloc.add(DeleteClientEvent(client.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientActionsBloc, ClientActionsState>(
      buildWhen: (previous, current) =>
          (previous.status == Status.loading) !=
          (current.status == Status.loading),
      builder: (context, state) {
        // كلمة المرور ليها مؤشر تحميل جوه الـ sheet نفسها.
        final busy = state.status == Status.loading &&
            state.data != ClientAction.changePassword;

        if (busy) {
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
          // عرض الـ PopupMenu الافتراضي ثابت (112–280) ومش بيتحجّم مع
          // ScreenUtil، فعلى التابلت النصوص المتحجّمة بـ `.sp` كانت بتعمل
          // overflow. `.r` بيكبّره بنفس نسبة الخط.
          constraints: BoxConstraints(minWidth: 112.r, maxWidth: 280.r),
          onSelected: (action) => _onSelected(context, action),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          itemBuilder: (_) => [
            _item(
              _MenuAction.edit,
              Icons.edit_outlined,
              'common.edit'.tr(),
            ),
            _item(
              _MenuAction.changePassword,
              Icons.lock_reset,
              'clients.change_password'.tr(),
            ),
            _item(
              _MenuAction.toggleActive,
              client.isActive
                  ? Icons.block_outlined
                  : Icons.check_circle_outline,
              (client.isActive ? 'clients.deactivate' : 'clients.activate')
                  .tr(),
            ),
            const PopupMenuDivider(),
            _item(
              _MenuAction.delete,
              Icons.delete_outline,
              'clients.delete'.tr(),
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
