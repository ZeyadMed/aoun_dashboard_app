import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../models/voucher_model.dart';
import '../treasury_widgets.dart';
import 'voucher_group_lines.dart';
import 'voucher_labels.dart';

/// كارت سند في الليستة: النوع والمبلغ، والطرف، والمرجع ورقم السند،
/// والتاريخ والخزنة. السند المجمّع بيفتح سطوره في `ExpansionTile`.
class VoucherCard extends StatelessWidget {
  const VoucherCard({super.key, required this.voucher, required this.onTap});

  final Voucher voucher;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = voucher;
    final (color, _) = voucherTypeColors(v.type);

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8.h,
            children: [
              Row(
                children: [
                  VoucherTypeChip(type: v.type, label: v.typeAr),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        AppFormat.money(v.amount),
                        maxLines: 1,
                        textDirection: TextDirection.ltr,
                        style: AppTextTheme.body1Bold.copyWith(color: color),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                v.partyLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
              Row(
                children: [
                  Flexible(
                    child: ReferenceTypeChip(
                      type: v.referenceType,
                      label: v.referenceTypeAr,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  const Spacer(),
                  VoucherNumberCopy(
                    full: v.voucherNumber,
                    short: v.shortNumber,
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TreasuryInfoLine(
                      icon: Icons.event_outlined,
                      text: AppFormat.date(v.date),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 2,
                    child: TreasuryInfoLine(
                      icon: Icons.account_balance_outlined,
                      text: v.treasuryName.isEmpty ? '-' : v.treasuryName,
                    ),
                  ),
                ],
              ),
              if (v.isGroup && v.groupLines.isNotEmpty) _GroupTile(voucher: v),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    return Theme(
      // من غير الخطوط اللي `ExpansionTile` بيرسمها فوق وتحت.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        leading: Icon(
          Icons.groups_outlined,
          size: 18.sp,
          color: AppColors.mainAppColor,
        ),
        title: Text(
          'vouchers.group_lines'.tr(
            namedArgs: {'count': '${voucher.groupLines.length}'},
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: AppColors.mainAppColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [VoucherGroupLinesList(lines: voucher.groupLines)],
      ),
    );
  }
}
