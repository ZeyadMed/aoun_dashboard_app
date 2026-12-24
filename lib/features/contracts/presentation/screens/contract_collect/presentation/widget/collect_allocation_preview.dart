import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/payment_allocator.dart';

/// معاينة لايف: "قسط 4 ← 1,000 ج.م (يكتمل)" لكل قسط الدفعة هتوصله.
///
/// بتتبني من جديد مع كل حرف في حقل المبلغ بس، مش الفورم كله.
class CollectAllocationPreview extends StatelessWidget {
  const CollectAllocationPreview({
    super.key,
    required this.amount,
    required this.compute,
    this.isEdit = false,
  });

  /// حقل المبلغ.
  final ValueNotifier<TextEditingValue> amount;

  /// [PaymentAllocator.forNew] أو [PaymentAllocator.forEdit] متجهّزة.
  final AllocationPreview Function(num amount) compute;

  /// في التعديل السيرفر بيعيد توزيع كل الدفعات — بنقول ده للمستخدم.
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'installments.preview_title'.tr(),
      icon: Icons.account_tree_outlined,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: amount,
          builder: (context, value, _) {
            final parsed = AppFormat.parseNumber(value.text) ?? 0;
            if (parsed <= 0) {
              return Text(
                'installments.preview_empty'.tr(),
                style: AppTextTheme.caption,
              );
            }

            final preview = compute(parsed);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8.h,
              children: [
                for (final line in preview.lines) _Line(line: line),
                if (preview.excess > 0)
                  _Note(
                    text: 'installments.preview_excess'.tr(
                      namedArgs: {'amount': AppFormat.money(preview.excess)},
                    ),
                    color: AppColors.error,
                  ),
                if (isEdit)
                  _Note(
                    text: 'installments.preview_edit_note'.tr(),
                    color: AppColors.textSecondary,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final AllocationLine line;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          line.completes
              ? Icons.check_circle_outline
              : Icons.timelapse_outlined,
          size: 18.sp,
          color: line.completes ? AppColors.success : AppColors.warning,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'installments.preview_line'.tr(
              namedArgs: {
                'n': '${line.sequence}',
                'amount': AppFormat.money(line.amount),
              },
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 8.w),
        line.completes
            ? AppChip(
                label: 'installments.completes'.tr(),
                color: AppColors.success,
                background: AppColors.successLight,
              )
            : AppChip(
                label: 'installments.partial'.tr(),
                color: AppColors.warning,
                background: AppColors.warningLight,
              ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 16.sp, color: color),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: AppTextTheme.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
