import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/client_details_model_request.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// كارت عقد في تبويب "العقود".
class ClientContractCard extends StatelessWidget {
  const ClientContractCard({
    super.key,
    required this.contract,
    required this.onTap,
    this.onCollect,
    this.onRemind,
    this.showPurchasePrice = false,
  });

  final ClientContract contract;
  final VoidCallback onTap;

  /// زرار "تحصيل" — `null` بيخفيه (عقد مش نشط أو مفيش صلاحية).
  final VoidCallback? onCollect;

  /// زرار "تذكير" بالواتساب — `null` بيخفيه (العقد مش نشط أو مفيش باقي).
  final VoidCallback? onRemind;

  /// `purchasePrice` (تكلفة العقد) للأدمن بس.
  final bool showPurchasePrice;

  @override
  Widget build(BuildContext context) {
    final title = contract.productNames ??
        'clients.contract_no'.tr(namedArgs: {'id': '${contract.id}'});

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ContractStatusChip(status: contract.status),
                ],
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                children: [
                  PaymentTypeChip(type: contract.paymentType),
                  if (contract.isDirectContract) const DirectContractChip(),
                ],
              ),
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: contract.paidRatio,
                  minHeight: 6.h,
                  backgroundColor: AppColors.bgTertiary,
                  valueColor: const AlwaysStoppedAnimation(AppColors.success),
                ),
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Expanded(
                    child: _Amount(
                      label: 'clients.paid'.tr(),
                      value: contract.totalPaid,
                      color: AppColors.success,
                    ),
                  ),
                  Expanded(
                    child: _Amount(
                      label: 'clients.total_remaining'.tr(),
                      value: contract.remainingAmount,
                      color: AppColors.warning,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              _Meta(contract: contract, showPurchasePrice: showPurchasePrice),
              if (onCollect != null || onRemind != null) ...[
                SizedBox(height: 10.h),
                Row(
                  spacing: 8.w,
                  children: [
                    if (onCollect != null)
                      Expanded(
                        flex: 3,
                        child: _CardButton(
                          label: 'installments.collect'.tr(),
                          icon: Icons.payments_outlined,
                          color: AppColors.mainAppColor,
                          onPressed: onCollect!,
                        ),
                      ),
                    if (onRemind != null)
                      Expanded(
                        flex: 2,
                        child: _CardButton(
                          label: 'clients.remind'.tr(),
                          icon: Icons.chat_outlined,
                          color: AppColors.success,
                          onPressed: onRemind!,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: Size(double.infinity, 40.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      icon: Icon(icon, size: 18.sp),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    required this.color,
    this.alignEnd = false,
  });

  final String label;
  final num value;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextTheme.caption.copyWith(fontSize: 11.sp)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppFormat.money(value),
            style: AppTextTheme.body2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// تاريخ البيع، المندوب، الأقساط، والتكلفة (للأدمن).
class _Meta extends StatelessWidget {
  const _Meta({required this.contract, required this.showPurchasePrice});

  final ClientContract contract;
  final bool showPurchasePrice;

  @override
  Widget build(BuildContext context) {
    final isDeferred = contract.paymentType == PaymentType.deferred &&
        contract.installmentsCount > 0;

    final items = <(IconData, String)>[
      if (contract.dateOfSale != null)
        (Icons.event_outlined, AppFormat.date(contract.dateOfSale)),
      if (contract.representativeName != null)
        (Icons.person_outline, contract.representativeName!),
      if (isDeferred)
        (
          Icons.calendar_month_outlined,
          '${contract.installmentsCount} × '
              '${AppFormat.money(contract.installmentAmount)} · '
              '${contract.paymentFrequency.label}',
        ),
      if (showPurchasePrice)
        (
          Icons.price_change_outlined,
          '${'clients.purchase_price'.tr()}: '
              '${AppFormat.money(contract.purchasePrice)}',
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 12.w,
      runSpacing: 4.h,
      children: [
        for (final (icon, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13.sp, color: AppColors.textHint),
              SizedBox(width: 4.w),
              // `ConstrainedBox` عشان نص طويل (اسم مندوب مثلاً) ميعملش
              // overflow جوه الـ Wrap على الشاشات الصغيرة.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 220.w),
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
