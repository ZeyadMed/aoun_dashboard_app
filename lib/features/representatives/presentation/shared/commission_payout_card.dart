// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/commission_payout_model.dart';
import 'commission_payout_sheet.dart';
import 'logic/commission_payout_actions_bloc.dart';

enum _PayoutMenuAction { edit, delete }

/// كارت سند صرف عمولة: المبلغ والمندوب والتاريخ والخزنة، ورقم السند مختصر
/// وجنبه زرار نسخ، وقايمة تعديل/حذف لو [canManage].
///
/// الحذف محتاج [CommissionPayoutActionsBloc] فوق في الشجرة.
class CommissionPayoutCard extends StatelessWidget {
  const CommissionPayoutCard({
    super.key,
    required this.payout,
    this.canManage = false,
    this.showRepresentative = true,
  });

  final CommissionPayout payout;

  /// تعديل وحذف (`Treasury.FullAccess`).
  final bool canManage;
  final bool showRepresentative;

  Future<void> _onSelected(
    BuildContext context,
    _PayoutMenuAction action,
  ) async {
    switch (action) {
      case _PayoutMenuAction.edit:
        await CommissionPayoutSheet.show(
          context,
          representativeId: payout.representativeId,
          representativeName: payout.representativeName,
          payout: payout,
        );
      case _PayoutMenuAction.delete:
        final bloc = context.read<CommissionPayoutActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'representatives.payout_delete_title'.tr(),
          message: 'representatives.payout_delete_body'.tr(
            namedArgs: {
              'amount': AppFormat.money(payout.amount),
              'treasury': payout.treasuryName,
            },
          ),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) {
          bloc.add(
            DeleteCommissionPayoutEvent(
              payout.representativeId,
              voucherId: payout.id,
            ),
          );
        }
    }
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: payout.voucherNumber));
    if (context.mounted) {
      AppSnack.info(context, 'representatives.voucher_copied'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = payout;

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
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          AppFormat.money(p.amount),
                          maxLines: 1,
                          style: AppTextTheme.h4.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      AppFormat.date(p.date),
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
                if (showRepresentative) ...[
                  SizedBox(height: 4.h),
                  _Line(icon: Icons.badge_outlined, text: p.representativeName),
                ],
                SizedBox(height: 4.h),
                _Line(
                  icon: Icons.account_balance_outlined,
                  text: p.treasuryName,
                ),
                if (p.notes != null) ...[
                  SizedBox(height: 4.h),
                  _Line(icon: Icons.notes_outlined, text: p.notes!),
                ],
                SizedBox(height: 6.h),
                InkWell(
                  onTap: () => _copy(context),
                  borderRadius: BorderRadius.circular(6.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          p.shortVoucherNumber,
                          textDirection: TextDirection.ltr,
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.mainAppColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.copy_rounded,
                          size: 14.sp,
                          color: AppColors.mainAppColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (canManage) _Menu(onSelected: (a) => _onSelected(context, a)),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.textHint),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.onSelected});

  final ValueChanged<_PayoutMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PayoutMenuAction>(
      icon: Icon(Icons.more_vert, size: 22.sp),
      constraints: BoxConstraints(minWidth: 112.r, maxWidth: 280.r),
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _PayoutMenuAction.edit,
          child: _MenuRow(icon: Icons.edit_outlined, label: 'common.edit'.tr()),
        ),
        PopupMenuItem(
          value: _PayoutMenuAction.delete,
          child: _MenuRow(
            icon: Icons.delete_outline,
            label: 'common.delete'.tr(),
            color: AppColors.error,
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.textPrimary;
    return Row(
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
    );
  }
}

/// نتيجة حذف سند من الكارت: رسالة نجاح أو رسالة السيرفر. (الصرف والتعديل
/// ليهم رسايلهم جوه الشيت.)
class CommissionPayoutDeleteListener extends StatelessWidget {
  const CommissionPayoutDeleteListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CommissionPayoutActionsBloc,
        CommissionPayoutActionsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.data == CommissionAction.delete,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            AppSnack.success(context, 'representatives.payout_deleted'.tr());
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: child,
    );
  }
}
