import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../treasury/presentation/shared/treasury_widgets.dart';
import '../../../../../models/sub_account_transfer_model.dart';

/// كارت تحويل: "{من} ← {إلى}"، والمبلغ بخط عريض، والتاريخ، والملاحظات.
class SubAccountTransferCard extends StatelessWidget {
  const SubAccountTransferCard({
    super.key,
    required this.transfer,
    this.onLongPress,
  });

  final SubAccountTransfer transfer;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = transfer;
    final notes = t.notes?.trim() ?? '';

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              _Route(from: t.fromSubAccountName, to: t.toSubAccountName),
              if (notes.isNotEmpty)
                TreasuryInfoLine(icon: Icons.notes_outlined, text: notes),
            ],
          ),
        ),
      ),
    );
  }
}

/// "حساب مكتب الشحن ← عهدة أحمد سمير".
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
          Icons.account_tree_outlined,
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
