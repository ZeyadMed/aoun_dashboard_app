// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../clients/presentation/shared/client_badges.dart';
import '../../models/due_installment_model.dart';
import 'home_badges.dart';

/// كارت قسط مستحق — في الرئيسية وفي شاشة "كل الأقساط المستحقة".
///
/// الضغط بيفتح تفاصيل العقد، و[onCollect] (لو مش `null`) بيظهر زرار
/// "تحصيل" — الشاشة بتبعته بس مع صلاحية `Clients.FullAccess`.
class DueInstallmentCard extends StatelessWidget {
  const DueInstallmentCard({
    super.key,
    required this.item,
    this.onTap,
    this.onCollect,
  });

  final DueInstallment item;
  final VoidCallback? onTap;
  final VoidCallback? onCollect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // السطر الأول: اسم العميل والحالة.
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.h4,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  DueInstallmentStatusChip(
                    status: item.status,
                    label: item.statusText,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              _ProductRow(item: item),
              SizedBox(height: 10.h),
              _AmountRow(item: item),
              SizedBox(height: 10.h),
              const Divider(height: 1, color: AppColors.border),
              SizedBox(height: 8.h),
              _Footer(item: item, onCollect: onCollect),
            ],
          ),
        ),
      ),
    );
  }
}

/// السطر التاني: المنتج و"القسط 4/12" وشريط تقدّم صغير.
class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.item});

  final DueInstallment item;

  @override
  Widget build(BuildContext context) {
    final progress = item.progress;

    return Row(
      children: [
        Icon(Icons.inventory_2_outlined, size: 14.sp, color: AppColors.textHint),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            item.productName ?? 'enums.unknown'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
        if (item.installmentProgress.isNotEmpty) ...[
          SizedBox(width: 8.w),
          // `Flexible` عشان يتقص بدل ما يعمل overflow لو المساحة ضاقت.
          Flexible(
            child: Text(
              'home.due.installment'.tr(
                namedArgs: {'progress': item.installmentProgress},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (progress != null) ...[
            SizedBox(width: 6.r),
            SizedBox(
              width: 40.r,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5.r,
                  backgroundColor: AppColors.bgTertiary,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.mainAppColor),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// السطر التالت: المبلغ بخط عريض، وتاريخ الاستحقاق، ونوع السداد.
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.item});

  final DueInstallment item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppFormat.money(item.amount),
              style: AppTextTheme.h3.copyWith(color: AppColors.mainAppColor),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Icon(Icons.event_outlined, size: 14.sp, color: AppColors.textHint),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            [item.dueDate, item.paymentType]
                .where((e) => e.isNotEmpty)
                .join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
      ],
    );
  }
}

/// آخر الكارت: المتبقي على العقد، والتقييم، وزرار التحصيل.
class _Footer extends StatelessWidget {
  const _Footer({required this.item, this.onCollect});

  final DueInstallment item;
  final VoidCallback? onCollect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'home.due.remaining'.tr(
              namedArgs: {'amount': AppFormat.money(item.remainingAmount)},
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 6.w),
        ClientRatingBadge(rating: item.rating),
        if (onCollect != null) ...[
          SizedBox(width: 8.r),
          // `Flexible`: الزرار بيتقص لو المساحة ضاقت بدل overflow.
          Flexible(
            child: FilledButton.icon(
              onPressed: onCollect,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.mainAppColor,
                padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 6.r),
                minimumSize: Size(0, 32.r),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              icon: Icon(Icons.payments_outlined, size: 16.sp),
              label: Text(
                'installments.collect'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.buttonSmall.copyWith(fontSize: 12.sp),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
