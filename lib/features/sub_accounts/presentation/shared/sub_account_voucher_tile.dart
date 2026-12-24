import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../treasury/presentation/shared/treasury_widgets.dart';
import '../../models/sub_account_voucher_model.dart';
import 'sub_account_widgets.dart';

/// صف سند في الكشف أو "كل السندات":
/// - أيقونة النوع (⬆️ أخضر للصرف، ⬇️ أحمر للتوريد) والمبلغ بالإشارة.
/// - التاريخ، و Chip الخزنة أو Badge "تحويل"، والملاحظات في سطر.
/// - تحت المبلغ: "الرصيد بعده: X".
///
/// [showAccountName] → اسم الحساب فوق الصف ("كل السندات").
class SubAccountVoucherTile extends StatelessWidget {
  const SubAccountVoucherTile({
    super.key,
    required this.voucher,
    this.showAccountName = false,
    this.onTap,
    this.onLongPress,
  });

  final SubAccountVoucher voucher;
  final bool showAccountName;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final v = voucher;
    final color = v.isReceipt ? AppColors.success : AppColors.error;
    final notes = v.notes?.trim() ?? '';

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: v.isReceipt
                      ? AppColors.successLight
                      : AppColors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  v.isReceipt ? Icons.north_rounded : Icons.south_rounded,
                  size: 18.sp,
                  color: color,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    if (showAccountName)
                      Text(
                        v.subAccountName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.body2.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Row(
                      children: [
                        Text(
                          AppFormat.date(v.date),
                          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: VoucherNumberCopy(
                            full: v.voucherNumber,
                            short: v.shortNumber,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: [
                        if (v.isTransfer)
                          const SubAccountTransferBadge()
                        else
                          AppChip(
                            label: v.treasuryName ?? '',
                            icon: Icons.account_balance_outlined,
                            color: AppColors.textSecondary,
                            background: AppColors.bgTertiary,
                          ),
                      ],
                    ),
                    if (notes.isNotEmpty)
                      Text(
                        notes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption,
                      ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 130.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SignedMoneyText(
                      v.signedAmount,
                      showSign: true,
                      alignment: AlignmentDirectional.centerEnd,
                      style: AppTextTheme.body1Bold,
                    ),
                    SizedBox(height: 2.h),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'sub_accounts.balance_after'.tr(
                          namedArgs: {
                            'amount': AppFormat.number(v.balanceAfter),
                          },
                        ),
                        maxLines: 1,
                        style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
