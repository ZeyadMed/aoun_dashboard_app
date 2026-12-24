import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../models/treasury_operation_model.dart';
import '../treasury_widgets.dart';

/// صف حركة خزنة: سهم ↓ أخضر للقبض أو ↑ أحمر للصرف، والبيان، ونوع الحركة،
/// والطرف، والوقت، والمبلغ بإشارته وتحته الرصيد بعد الحركة.
class OperationTile extends StatelessWidget {
  const OperationTile({
    super.key,
    required this.operation,
    required this.onTap,
    this.showTreasury = false,
  });

  final TreasuryOperation operation;
  final VoidCallback onTap;

  /// اسم الخزنة (لما الليستة فيها حركات كل الخزن).
  final bool showTreasury;

  @override
  Widget build(BuildContext context) {
    final op = operation;
    final party = op.displayPartyName;

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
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
              OperationDirectionIcon(isReceipt: op.isReceipt),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    Text(
                      op.description.isEmpty ? '-' : op.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    ReferenceTypeChip(type: op.referenceType),
                    if (party != null)
                      TreasuryInfoLine(icon: Icons.person_outline, text: party),
                    if (showTreasury && op.treasuryName.isNotEmpty)
                      TreasuryInfoLine(
                        icon: Icons.account_balance_outlined,
                        text: op.treasuryName,
                      ),
                    TreasuryInfoLine(
                      icon: Icons.schedule,
                      text: AppFormat.time(op.date),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 4.h,
                  children: [
                    SignedMoneyText(
                      op.signedAmount,
                      showSign: true,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        'treasury_common.balance_after'.tr(
                          namedArgs: {
                            'amount': AppFormat.money(op.balanceAfter),
                          },
                        ),
                        maxLines: 1,
                        style: AppTextTheme.caption.copyWith(
                          fontSize: 11.sp,
                          color: treasurySignedColor(
                            op.balanceAfter,
                            positive: AppColors.textSecondary,
                          ),
                        ),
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

/// دايرة السهم: ↓ أخضر للقبض (فلوس داخلة)، ↑ أحمر للصرف (فلوس خارجة).
class OperationDirectionIcon extends StatelessWidget {
  const OperationDirectionIcon({
    super.key,
    required this.isReceipt,
    this.size = 36,
  });

  final bool isReceipt;

  /// قبل التحجيم.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: isReceipt ? AppColors.successLight : AppColors.errorLight,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isReceipt ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
        size: (size / 2).sp,
        color: isReceipt ? AppColors.success : AppColors.error,
      ),
    );
  }
}
