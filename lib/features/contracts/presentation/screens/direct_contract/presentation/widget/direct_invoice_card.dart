import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_boxes.dart';
import 'direct_contract_controller.dart';
import 'direct_lookup_options.dart';

/// كارت فاتورة المورد في خطوة الأصناف (الـ draft ليه الأولوية على
/// المربوطة).
class DirectInvoiceCard extends StatelessWidget {
  const DirectInvoiceCard({
    super.key,
    required this.controller,
    required this.onEdit,
  });

  final DirectContractController controller;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final lookups = context.directLookups;
    final draft = controller.invoiceDraft;
    final linked = controller.linkedInvoice;

    final supplierId = draft?.supplierId ?? linked?.supplierId;
    final treasuryId = draft?.treasuryId ?? linked?.treasuryId;
    final num total = draft?.grandTotal ?? linked?.totalAmount ?? 0;
    final num paid = draft?.paidAmount ?? linked?.paidAmount ?? 0;
    final rest = AppFormat.round2(total - paid);
    final number = linked?.invoiceNumber.trim() ?? '';

    final status = draft != null
        ? (controller.isEdit
              ? 'direct_contract.invoice.status_draft_edit'
              : 'direct_contract.invoice.status_draft_create')
        : 'direct_contract.invoice.status_linked';

    String nameOr(String? name, int? id) => name ?? (id == null ? '—' : '#$id');

    final cells = <(String, String)>[
      (
        'direct_contract.invoice.supplier'.tr(),
        nameOr(
          lookups.supplierName(supplierId) ?? controller.supplierFallbackName,
          supplierId,
        ),
      ),
      ('direct_contract.invoice.total'.tr(), AppFormat.money(total)),
      ('direct_contract.invoice.paid'.tr(), AppFormat.money(paid)),
      (
        'direct_contract.invoice.remaining'.tr(),
        AppFormat.money(rest < 0 ? 0 : rest),
      ),
      if (treasuryId != null)
        (
          'direct_contract.invoice.treasury'.tr(),
          nameOr(lookups.treasuryName(treasuryId), treasuryId),
        ),
    ];

    return DirectAccentBox(
      color: AppColors.bgSecondary,
      outlined: true,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'direct_contract.invoice.title'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (number.isNotEmpty) ...[
                SizedBox(width: 6.w),
                Text(
                  number,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.caption.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ],
          ),
          Text(
            status.tr(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              fontSize: 11.sp,
              color: AppColors.textHint,
            ),
          ),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              DirectInvoiceButton(
                label: 'direct_contract.invoice.edit'.tr(),
                onPressed: onEdit,
              ),
              if (draft != null)
                DirectOutlineButton(
                  label:
                      (controller.isEdit
                              ? 'direct_contract.invoice.discard'
                              : 'direct_contract.invoice.remove')
                          .tr(),
                  color: AppColors.error,
                  onPressed: controller.removeInvoiceDraft,
                ),
            ],
          ),
          _Grid(cells: cells),
        ],
      ),
    );
  }
}

/// label صغير رمادي فوق، والقيمة bold تحت.
class _Grid extends StatelessWidget {
  const _Grid({required this.cells});

  final List<(String, String)> cells;

  @override
  Widget build(BuildContext context) {
    final columns = context.responsiveValue<int>(
      smallMobile: 2,
      mobile: 3,
      tablet: 5,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 10.w;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: 8.h,
          children: [
            for (final (label, value) in cells)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.textHint,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
