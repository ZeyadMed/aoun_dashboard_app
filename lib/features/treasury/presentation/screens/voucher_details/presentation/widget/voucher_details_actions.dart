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
import '../../../../../models/voucher_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/vouchers/voucher_labels.dart';

/// "فتح العقد" لسندات العقود، والتعديل والحذف حسب `canEdit`/`canDelete`
/// ودور المستخدم. السند المجمّع مينفعش يتعدّل ولا يتحذف.
class VoucherDetailsActions extends StatelessWidget {
  const VoucherDetailsActions({super.key, required this.voucher});

  final Voucher voucher;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'treasury_common.delete_confirm_title'.tr(),
      message: voucher.isManual
          ? 'vouchers.delete_confirm'.tr()
          : 'vouchers.delete_confirm_origin'.tr(
              namedArgs: {'type': voucher.referenceLabel},
            ),
      confirmLabel: 'common.delete'.tr(),
    );
    if (!confirmed || !context.mounted) return;
    context.read<TreasuryActionsBloc>().add(
      RunTreasuryActionEvent(DeleteVoucherAction(voucher.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final allowed =
        !voucher.isGroup &&
        permissions.canChangeTreasuryEntry(voucher.referenceType);
    final canEdit = voucher.canEdit && allowed;
    final canDelete = voucher.canDelete && allowed;
    final contractId = voucher.referenceId;
    final showContract = voucher.referenceType.isContract && contractId != null;

    if (!canEdit && !canDelete && !showContract) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        if (showContract)
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRouter.contractDetailsPath(contractId)),
            icon: Icon(Icons.description_outlined, size: 18.sp),
            label: Text(
              'treasury_common.open_contract'.tr(),
              style: AppTextTheme.body2.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: _style(AppColors.mainAppColor),
          ),
        if (canEdit || canDelete)
          Row(
            spacing: 10.w,
            children: [
              if (canEdit)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      AppRouter.voucherEditPath(voucher.id),
                      extra: voucher,
                    ),
                    icon: Icon(Icons.edit_outlined, size: 18.sp),
                    label: Text(
                      'common.edit'.tr(),
                      style: AppTextTheme.buttonSmall,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.mainAppColor,
                      minimumSize: Size.fromHeight(48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              if (canDelete)
                Expanded(
                  child: _DeleteButton(onPressed: () => _delete(context)),
                ),
            ],
          ),
      ],
    );
  }

  static ButtonStyle _style(Color color) => OutlinedButton.styleFrom(
    foregroundColor: color,
    side: BorderSide(color: color),
    minimumSize: Size.fromHeight(48.h),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
  );
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final busy = context.select<TreasuryActionsBloc, bool>(
      (bloc) => bloc.state.status == Status.loading,
    );

    return OutlinedButton.icon(
      onPressed: busy ? null : onPressed,
      icon: busy
          ? SizedBox(
              width: 16.r,
              height: 16.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.delete_outline, size: 18.sp),
      label: Text(
        'common.delete'.tr(),
        style: AppTextTheme.body2.copyWith(
          color: AppColors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: VoucherDetailsActions._style(AppColors.error),
    );
  }
}
