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
import '../../../../../../clients/presentation/shared/reminder/client_reminder_sheet.dart';
import '../../../../../models/contract_details_model.dart';
import '../logic/contract_actions_bloc.dart';
import 'contract_confirm_dialogs.dart';
import 'contract_share_sheet.dart';

enum _MenuAction { edit, cancel, delete, share, remind }

/// قايمة (⋮) العقد.
///
/// المشاركة والتذكير (لو العقد عليه باقي) متاحين لأي حد يقدر يشوف العقد. التعديل والإلغاء والحذف محتاجين
/// `Clients.FullAccess`، وكل واحد بيظهر بس لو حالة العقد تسمح بيه.
/// أثناء تنفيذ أكشن بيظهر مؤشر تحميل مكان القايمة.
class ContractDetailsMenu extends StatelessWidget {
  const ContractDetailsMenu({super.key, required this.details});

  final ContractDetails details;

  Future<void> _onSelected(BuildContext context, _MenuAction action) async {
    final bloc = context.read<ContractActionsBloc>();
    final clientId = details.client.id;

    switch (action) {
      case _MenuAction.edit:
        // التفاصيل الكاملة بتتبعت للفورم عشان يتملي بالقيم الحالية.
        await context.push(
          AppRouter.contractEditPath(details.id),
          extra: details,
        );

      case _MenuAction.cancel:
        final confirmed = await CancelContractDialog.show(
          context,
          details: details,
        );
        if (confirmed) {
          bloc.add(CancelContractEvent(details.id, clientId: clientId));
        }

      case _MenuAction.delete:
        final confirmed = await DeleteContractDialog.show(
          context,
          details: details,
        );
        if (confirmed) {
          bloc.add(DeleteContractEvent(details.id, clientId: clientId));
        }

      case _MenuAction.share:
        await ContractShareSheet.show(context, details: details);

      case _MenuAction.remind:
        await ClientReminderSheet.show(
          context,
          clientId: clientId,
          contractId: details.id,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageContracts;

    return BlocBuilder<ContractActionsBloc, ContractActionsState>(
      buildWhen: (previous, current) =>
          (previous.status == Status.loading) !=
          (current.status == Status.loading),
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
          // عرض الـ PopupMenu الافتراضي ثابت (112–280) ومش بيتحجّم مع
          // ScreenUtil، فـ `.r` بيكبّره بنفس نسبة الخط على التابلت.
          constraints: BoxConstraints(minWidth: 112.r, maxWidth: 280.r),
          onSelected: (action) => _onSelected(context, action),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          itemBuilder: (_) => [
            if (canManage && details.isEditable)
              _item(_MenuAction.edit, Icons.edit_outlined, 'common.edit'.tr()),
            _item(
              _MenuAction.share,
              Icons.share_outlined,
              'contracts.share'.tr(),
            ),
            if (details.canCollect)
              _item(
                _MenuAction.remind,
                Icons.chat_outlined,
                'client_reminder.contract_action'.tr(),
              ),
            if (canManage && details.isCancellable) ...[
              const PopupMenuDivider(),
              _item(
                _MenuAction.cancel,
                Icons.block_outlined,
                'contracts.cancel_contract'.tr(),
                color: AppColors.warning,
              ),
            ],
            if (canManage && details.isDeletable) ...[
              const PopupMenuDivider(),
              _item(
                _MenuAction.delete,
                Icons.delete_outline,
                'contracts.delete_contract'.tr(),
                color: AppColors.error,
              ),
            ],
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
