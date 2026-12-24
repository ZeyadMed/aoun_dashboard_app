import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/vouchers/voucher_group_lines.dart';
import '../../../../shared/vouchers/voucher_labels.dart';

/// بيانات السند: الخزنة، الطرف، المرجع، التاريخ، الملاحظات.
class VoucherDetailsInfo extends StatelessWidget {
  const VoucherDetailsInfo({super.key, required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    final notes = voucher.notes?.trim() ?? '';

    return AppInfoCard(
      rows: [
        AppInfoRowData(
          Icons.account_balance_outlined,
          'treasury_common.treasury'.tr(),
          voucher.treasuryName.isEmpty ? '-' : voucher.treasuryName,
        ),
        AppInfoRowData(
          Icons.person_outline,
          'vouchers.party'.tr(),
          voucher.partyLabel,
        ),
        AppInfoRowData(
          Icons.link,
          'vouchers.reference'.tr(),
          voucher.referenceLabel,
        ),
        AppInfoRowData(
          Icons.event_outlined,
          'treasury_common.date'.tr(),
          AppFormat.date(voucher.date),
        ),
        if (notes.isNotEmpty)
          AppInfoRowData(
            Icons.notes_outlined,
            'treasury_common.notes'.tr(),
            notes,
          ),
      ],
    );
  }
}

/// توزيع دفعة التحصيل على الأقساط: "قسط رقم N ← المبلغ".
class VoucherAllocationsSection extends StatelessWidget {
  const VoucherAllocationsSection({super.key, required this.allocations});

  final List<InstallmentAllocation> allocations;

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'vouchers.allocations'.tr(),
      icon: Icons.format_list_numbered,
      children: [
        Column(
          children: [
            for (var i = 0; i < allocations.length; i++) ...[
              _AllocationRow(allocation: allocations[i]),
              if (i < allocations.length - 1)
                const Divider(height: 1, color: AppColors.border),
            ],
          ],
        ),
      ],
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({required this.allocation});

  final InstallmentAllocation allocation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'vouchers.installment_no'.tr(
                namedArgs: {'number': '${allocation.sequence}'},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2,
            ),
          ),
          Icon(Icons.arrow_back, size: 14.sp, color: AppColors.textHint),
          SizedBox(width: 8.w),
          Text(
            AppFormat.money(allocation.amount),
            textDirection: TextDirection.ltr,
            style: AppTextTheme.captionBold.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

/// سطور السند المجمّع.
class VoucherGroupSection extends StatelessWidget {
  const VoucherGroupSection({super.key, required this.lines});

  final List<VoucherGroupLine> lines;

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'vouchers.group_lines'.tr(namedArgs: {'count': '${lines.length}'}),
      icon: Icons.groups_outlined,
      children: [VoucherGroupLinesList(lines: lines)],
    );
  }
}
