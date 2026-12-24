import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/treasury_transfer_model.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_widgets.dart';
import 'transfer_form_sheet.dart';

enum _TransferMenuAction { edit, delete }

/// كارت تحويل: من ← إلى، والمبلغ، والتاريخ، والملاحظات، وقايمة تعديل/حذف
/// لو [canManage]. الحذف محتاج [TreasuryActionsBloc] فوق في الشجرة.
class TransferCard extends StatelessWidget {
  const TransferCard({
    super.key,
    required this.transfer,
    this.canManage = false,
  });

  final TreasuryTransfer transfer;

  /// `Treasury.FullAccess`.
  final bool canManage;

  Future<void> _onSelected(
    BuildContext context,
    _TransferMenuAction action,
  ) async {
    switch (action) {
      case _TransferMenuAction.edit:
        await TransferFormSheet.show(context, transfer: transfer);
      case _TransferMenuAction.delete:
        final bloc = context.read<TreasuryActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'treasury_common.delete_confirm_title'.tr(),
          message: 'transfers.delete_body'.tr(
            namedArgs: {
              'amount': AppFormat.money(transfer.amount),
              'from': transfer.fromTreasuryName,
              'to': transfer.toTreasuryName,
            },
          ),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) {
          bloc.add(RunTreasuryActionEvent(DeleteTransferAction(transfer.id)));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = transfer;
    final notes = t.notes?.trim() ?? '';

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 4.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6.h,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          AppFormat.money(t.amount),
                          maxLines: 1,
                          style: AppTextTheme.h4.copyWith(
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      AppFormat.date(t.transferDate),
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
                _Route(from: t.fromTreasuryName, to: t.toTreasuryName),
                if (notes.isNotEmpty)
                  TreasuryInfoLine(icon: Icons.notes_outlined, text: notes),
              ],
            ),
          ),
          if (canManage)
            PopupMenuButton<_TransferMenuAction>(
              onSelected: (a) => _onSelected(context, a),
              icon: Icon(Icons.more_vert, size: 20.sp),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _TransferMenuAction.edit,
                  child: _MenuRow(
                    icon: Icons.edit_outlined,
                    label: 'common.edit'.tr(),
                  ),
                ),
                PopupMenuItem(
                  value: _TransferMenuAction.delete,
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

/// "الخزنة الرئيسية ← خزنة أحمد".
class _Route extends StatelessWidget {
  const _Route({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final style = AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600);
    return Row(
      children: [
        Icon(
          Icons.account_balance_outlined,
          size: 14.sp,
          color: AppColors.textHint,
        ),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            from,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: AppColors.error),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          // RTL: السهم بيشاور ناحية الشمال (من ← إلى).
          child: Icon(
            Icons.arrow_back_rounded,
            size: 16.sp,
            color: AppColors.textSecondary,
          ),
        ),
        Flexible(
          child: Text(
            to,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: AppColors.success),
          ),
        ),
      ],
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
        Icon(icon, size: 18.sp, color: color),
        SizedBox(width: 8.w),
        Text(label, style: AppTextTheme.body2.copyWith(color: color)),
      ],
    );
  }
}
