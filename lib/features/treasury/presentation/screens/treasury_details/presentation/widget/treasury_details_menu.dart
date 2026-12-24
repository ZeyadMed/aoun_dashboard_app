import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/transfers/transfer_form_sheet.dart';
import '../logic/treasury_details_bloc.dart';

enum _MenuAction { transfer, edit, delete }

/// قايمة (⋮) لـ `Treasury.FullAccess` بس: تحويل من الخزنة، تعديل، حذف.
/// أثناء أي عملية بتتحول لمؤشر تحميل.
class TreasuryDetailsMenu extends StatelessWidget {
  const TreasuryDetailsMenu({super.key});

  Future<void> _onSelected(
    BuildContext context,
    Treasury treasury,
    _MenuAction action,
  ) async {
    switch (action) {
      case _MenuAction.transfer:
        await TransferFormSheet.show(
          context,
          initialFromTreasuryId: treasury.id,
        );

      case _MenuAction.edit:
        await context.push(
          AppRouter.treasuryEditPath(treasury.id),
          extra: treasury,
        );

      case _MenuAction.delete:
        final actions = context.read<TreasuryActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'treasury_common.delete_confirm_title'.tr(),
          message: 'treasuries.delete_message'.tr(
            namedArgs: {'name': treasury.name},
          ),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) {
          actions.add(
            RunTreasuryActionEvent(DeleteTreasuryAction(treasury.id)),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageTreasury) {
      return const SizedBox.shrink();
    }

    final treasury = context.select<TreasuryDetailsBloc, Treasury?>(
      (b) => b.state.data,
    );
    final busy = context.select<TreasuryActionsBloc, bool>(
      (b) => b.state.status == Status.loading,
    );
    if (treasury == null) return const SizedBox.shrink();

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
      constraints: BoxConstraints(minWidth: 112.r, maxWidth: 280.r),
      onSelected: (action) => _onSelected(context, treasury, action),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      itemBuilder: (_) => [
        if (treasury.isSelectable)
          _item(
            _MenuAction.transfer,
            Icons.swap_horiz_rounded,
            'treasuries.transfer_from'.tr(),
          ),
        // خزن الأرباح افتراضية ومتتعدّلش من هنا.
        if (!treasury.type.isProfits)
          _item(_MenuAction.edit, Icons.edit_outlined, 'common.edit'.tr()),
        const PopupMenuDivider(),
        _item(
          _MenuAction.delete,
          Icons.delete_outline,
          'treasuries.delete'.tr(),
          color: AppColors.error,
        ),
      ],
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
