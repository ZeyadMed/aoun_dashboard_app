import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../client_contact_actions.dart';
import 'client_reminder_message.dart';
import 'client_reminders.dart';

/// عقود مندوب واحد: زرار الإجمالي، وزرار لكل عقد.
class ClientReminderGroup extends StatelessWidget {
  const ClientReminderGroup({
    super.key,
    required this.group,
    required this.onSendTotal,
    required this.onSendContract,
    this.showTotal = true,
  });

  final RepresentativeReminder group;
  final VoidCallback onSendTotal;
  final ValueChanged<ContractReminder> onSendContract;

  /// `false` لو الشيت مفتوح على عقد واحد.
  final bool showTotal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10.h,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 18.sp, color: AppColors.textHint),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  ClientReminderMessage.representativeName(
                    group.representativeName,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (showTotal) ...[
            _Amounts(overdue: group.overdue, remaining: group.remaining),
            if (group.overdue > 0)
              AppSubmitButton(
                label: 'client_reminder.send_total'.tr(),
                icon: Icons.chat_outlined,
                onPressed: onSendTotal,
              )
            else
              Text(
                'client_reminder.no_overdue'.tr(),
                style: AppTextTheme.caption,
              ),
          ],
          for (final contract in group.contracts) ...[
            if (showTotal) Divider(height: 1, color: AppColors.border),
            _ContractRow(
              contract: contract,
              onSend: () => onSendContract(contract),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContractRow extends StatelessWidget {
  const _ContractRow({required this.contract, required this.onSend});

  final ContractReminder contract;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4.h,
            children: [
              Text(
                ClientReminderMessage.contractTitle(contract),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2,
              ),
              _Amounts(
                overdue: contract.overdue,
                remaining: contract.remaining,
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        ContactActionButton(
          icon: Icons.chat_outlined,
          color: AppColors.whatsapp,
          background: AppColors.whatsappLight,
          tooltip: 'client_reminder.send_contract'.tr(),
          onTap: onSend,
        ),
      ],
    );
  }
}

class _Amounts extends StatelessWidget {
  const _Amounts({required this.overdue, required this.remaining});

  final num overdue;
  final num remaining;

  @override
  Widget build(BuildContext context) {
    Widget amount(String label, num value, Color color) => Text(
      '$label: ${AppFormat.money(value)}',
      style: AppTextTheme.caption.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );

    return Wrap(
      spacing: 14.w,
      runSpacing: 2.h,
      children: [
        amount(
          'clients.total_overdue'.tr(),
          overdue,
          overdue > 0 ? AppColors.error : AppColors.textSecondary,
        ),
        amount('clients.total_remaining'.tr(), remaining, AppColors.warning),
      ],
    );
  }
}
