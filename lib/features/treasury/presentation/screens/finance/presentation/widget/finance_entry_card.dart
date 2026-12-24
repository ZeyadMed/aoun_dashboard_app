import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/finance_entry_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/treasury_widgets.dart';
import 'finance_form_sheet.dart';
import 'finance_total_card.dart';

/// صف مصروف/إيراد. التعديل والحذف بالسحب (لو [canManage]): من البداية
/// للنهاية تعديل، والعكس حذف. الصف مش بيختفي — الليستة بتتحدّث لوحدها بعد
/// النجاح.
class FinanceEntryCard extends StatelessWidget {
  const FinanceEntryCard({
    super.key,
    required this.kind,
    required this.entry,
    required this.canManage,
  });

  final FinanceKind kind;
  final FinanceEntry entry;
  final bool canManage;

  Future<bool> _onSwipe(
    BuildContext context,
    DismissDirection direction,
  ) async {
    if (direction == DismissDirection.startToEnd) {
      await FinanceFormSheet.show(context, kind: kind, entry: entry);
      return false;
    }
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'treasury_common.delete_confirm_title'.tr(),
      message: kind
          .key('delete_confirm')
          .tr(namedArgs: {'amount': AppFormat.money(entry.amount)}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed && context.mounted) {
      context.read<TreasuryActionsBloc>().add(
        RunTreasuryActionEvent(DeleteFinanceEntryAction(kind, entry.id)),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final card = _FinanceEntryContent(kind: kind, entry: entry);
    if (!canManage) return card;

    return Dismissible(
      key: ValueKey('finance-${kind.name}-${entry.id}'),
      confirmDismiss: (direction) => _onSwipe(context, direction),
      background: _SwipeBackground(
        icon: Icons.edit_outlined,
        label: 'common.edit'.tr(),
        color: AppColors.mainAppColor,
        background: AppColors.mainLight,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        icon: Icons.delete_outline,
        label: 'common.delete'.tr(),
        color: AppColors.error,
        background: AppColors.errorLight,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: card,
    );
  }
}

class _FinanceEntryContent extends StatelessWidget {
  const _FinanceEntryContent({required this.kind, required this.entry});

  final FinanceKind kind;
  final FinanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final (color, background) = financeKindColors(kind);
    final notes = entry.notes?.trim() ?? '';
    final representative =
        entry.representativeId == null || entry.representativeId == 0
        ? 'treasury_common.management'.tr()
        : entry.representativeName ?? 'treasury_common.representative'.tr();
    final number = entry.number;
    final shortNumber = number.length <= 8
        ? number
        : '…${number.substring(number.length - 8)}';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6.h,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  notes.isNotEmpty ? notes : number,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 130.w),
                child: SignedMoneyText(
                  entry.amount,
                  positiveColor: color,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            ],
          ),
          TreasuryInfoLine(
            icon: Icons.account_balance_outlined,
            text: '${entry.treasuryName} · $representative',
          ),
          Row(
            children: [
              Expanded(
                child: TreasuryInfoLine(
                  icon: Icons.calendar_today_outlined,
                  text: AppFormat.date(entry.date),
                ),
              ),
              VoucherNumberCopy(full: number, short: shortNumber),
            ],
          ),
          if (entry.representativeCommission > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppChip(
                icon: Icons.badge_outlined,
                label: kind
                    .key('commission')
                    .tr(
                      namedArgs: {
                        'amount': AppFormat.money(
                          entry.representativeCommission,
                        ),
                      },
                    ),
                color: color,
                background: background,
              ),
            ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22.sp, color: color),
          SizedBox(height: 2.h),
          Text(
            label,
            style: AppTextTheme.caption.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
