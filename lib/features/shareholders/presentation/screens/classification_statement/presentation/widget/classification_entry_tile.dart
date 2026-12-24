import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/movement_icon.dart';
import '../../../../shared/shareholder_styles.dart';

/// حركة في كشف التصنيف. الضغط بيفتح المساهم، و`shareholderId = 0` = الشركة
/// (بيفتح كشف الشركة).
class ClassificationEntryTile extends StatelessWidget {
  const ClassificationEntryTile({super.key, required this.entry});

  final ClassificationStatementEntry entry;

  void _open(BuildContext context) {
    final id = entry.shareholderId;
    if (id == null) return;
    if (id == Shareholder.companyId) {
      context.push(AppRouter.companyProfitStatement);
    } else {
      context.push(AppRouter.shareholderDetailsPath(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final style = MovementStyle.ofEntry(e.type);
    final isCompany = e.shareholderId == Shareholder.companyId;
    final name = isCompany
        ? 'shareholders.company'.tr()
        : (e.shareholderName.isEmpty ? '-' : e.shareholderName);
    final notes = e.notes;

    return InventoryCard(
      onTap: e.shareholderId == null ? null : () => _open(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MovementIcon(style: style),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    if (e.typeAr.isNotEmpty) e.typeAr else e.type.label,
                    AppFormat.date(e.date),
                    if (e.treasuryName.isNotEmpty) e.treasuryName,
                    if (e.voucherNumber.isNotEmpty)
                      'shareholders.voucher_no'.tr(
                        namedArgs: {'number': e.voucherNumber},
                      ),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (notes != null)
                  Text(
                    notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                signedMoney(e.signedAmount),
                style: AppTextTheme.body2.copyWith(
                  color: style.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'shareholders.balance_after'.tr(
                  namedArgs: {'amount': AppFormat.number(e.runningBalance)},
                ),
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
