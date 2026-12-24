import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../models/voucher_model.dart';

/// سطور السند المجمّع (ترحيل الأرباح لرأس المال): الاسم والخزنة والمبلغ.
class VoucherGroupLinesList extends StatelessWidget {
  const VoucherGroupLinesList({super.key, required this.lines});

  final List<VoucherGroupLine> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          _GroupLineRow(line: lines[i]),
          if (i < lines.length - 1)
            const Divider(height: 1, color: AppColors.border),
        ],
      ],
    );
  }
}

class _GroupLineRow extends StatelessWidget {
  const _GroupLineRow({required this.line});

  final VoucherGroupLine line;

  @override
  Widget build(BuildContext context) {
    final subtitle = line.treasuryName ?? line.voucherNumber;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.person_outline, size: 16.sp, color: AppColors.textHint),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name.isEmpty ? '-' : line.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            AppFormat.money(line.amount),
            textDirection: TextDirection.ltr,
            style: AppTextTheme.captionBold,
          ),
        ],
      ),
    );
  }
}
