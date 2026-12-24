import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/treasury_widgets.dart';
import '../../../../shared/vouchers/voucher_labels.dart';

/// رأس الإيصال بلون نوع السند: الأيقونة والنوع، والمبلغ بخط كبير، ورقم
/// السند (بيتنسخ).
class VoucherReceiptHeader extends StatelessWidget {
  const VoucherReceiptHeader({super.key, required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    final (color, background) = voucherTypeColors(voucher.type);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        spacing: 8.h,
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              voucher.isReceipt ? Icons.south_west : Icons.north_east,
              size: 24.sp,
              color: color,
            ),
          ),
          Text(
            voucher.typeLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body1Bold.copyWith(color: color),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppFormat.money(voucher.amount),
              maxLines: 1,
              textDirection: TextDirection.ltr,
              style: AppTextTheme.h1.copyWith(color: color),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'vouchers.number'.tr(),
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: VoucherNumberCopy(
                  full: voucher.voucherNumber,
                  short: voucher.shortNumber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
