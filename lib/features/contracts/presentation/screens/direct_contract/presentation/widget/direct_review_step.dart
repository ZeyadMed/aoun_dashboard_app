import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_boxes.dart';
import '../logic/direct_contract_bloc.dart';
import 'direct_contract_controller.dart';
import 'direct_lookup_options.dart';
import 'direct_review_items_table.dart';

/// الخطوة 4: مراجعة العقد، الفاتورة، الأصناف، والملخص — ورسالة خطأ السيرفر
/// تحت لو الحفظ فشل (البيانات كلها بتفضل زي ما هي).
class DirectReviewStep extends StatelessWidget {
  const DirectReviewStep({super.key, required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    final lookups = context.directLookups;
    final c = controller;
    final s = c.summary;
    final draft = c.invoiceDraft;
    final linked = c.linkedInvoice;

    String nameOr(String? name, int? id) => name ?? (id == null ? '—' : '#$id');
    String t(String key) => 'direct_contract.review.$key'.tr();

    final invoiceSupplier = draft?.supplierId ?? linked?.supplierId;
    final invoiceTreasury = draft?.treasuryId ?? linked?.treasuryId;
    final num invoiceTotal = draft?.grandTotal ?? linked?.totalAmount ?? 0;
    final num invoicePaid = draft?.paidAmount ?? linked?.paidAmount ?? 0;
    final invoiceRest = AppFormat.round2(invoiceTotal - invoicePaid);
    final invoiceNo = linked?.invoiceNumber.trim() ?? '';
    final supplierName = nameOr(
      lookups.supplierName(c.supplierId) ?? c.supplierFallbackName,
      c.supplierId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        DirectSummaryBox(
          title: t('title'),
          children: [
            DirectSummaryRow(
              label: t('contract_type'),
              value: c.paymentType.label,
              bold: true,
            ),
            DirectSummaryRow(
              label: t('client'),
              value: nameOr(
                lookups.clientName(c.clientId) ?? c.clientFallbackName,
                c.clientId,
              ),
              bold: true,
            ),
            DirectSummaryRow(
              label: t('sale_date'),
              value: AppFormat.date(c.dateOfSale),
              ltrValue: true,
            ),
            DirectSummaryRow(
              label: t('representative'),
              value: c.representativeId == null
                  ? 'direct_contract.management'.tr()
                  : nameOr(
                      lookups.representativeName(c.representativeId) ??
                          c.representativeFallbackName,
                      c.representativeId,
                    ),
            ),
            if (c.showCommission)
              DirectSummaryRow(
                label: t('commission'),
                value: c.commissionValue == null
                    ? t('default_rate')
                    : AppFormat.percent(c.commissionValue),
              ),
            if (c.supplierId != null)
              DirectSummaryRow(label: t('supplier'), value: supplierName),
            DirectSummaryRow(
              label: t('treasury'),
              value: nameOr(lookups.treasuryName(c.treasuryId), c.treasuryId),
            ),
          ],
        ),
        if (c.hasInvoice)
          DirectSummaryBox(
            title: invoiceNo.isEmpty
                ? t('invoice_title')
                : '${t('invoice_title')} $invoiceNo',
            children: [
              DirectSummaryRow(
                label: t('supplier'),
                value: nameOr(
                  lookups.supplierName(invoiceSupplier) ??
                      c.supplierFallbackName,
                  invoiceSupplier,
                ),
              ),
              DirectSummaryRow(
                label: t('invoice_total'),
                value: AppFormat.money(invoiceTotal),
              ),
              DirectSummaryRow(
                label: t('invoice_paid'),
                value: AppFormat.money(invoicePaid),
              ),
              if (invoiceTreasury != null)
                DirectSummaryRow(
                  label: t('invoice_treasury'),
                  value: nameOr(
                    lookups.treasuryName(invoiceTreasury),
                    invoiceTreasury,
                  ),
                ),
              DirectSummaryRow(
                label: t('invoice_remaining'),
                value: AppFormat.money(invoiceRest < 0 ? 0 : invoiceRest),
                bold: true,
              ),
              DirectSummaryRow(
                label: t('invoice_status'),
                value: draft != null ? t('status_draft') : t('status_linked'),
              ),
            ],
          ),
        DirectReviewItemsTable(items: c.items),
        DirectSummaryBox(
          children: [
            if (s.totalCost > 0)
              DirectSummaryRow(
                label: t('total_cost'),
                value: AppFormat.roundedMoney(s.totalCost),
              ),
            DirectSummaryRow(
              label: t('cash_price'),
              value: AppFormat.roundedMoney(c.cashPriceValue),
              bold: true,
            ),
            if (s.totalCost > 0)
              DirectSummaryRow(
                label: t('gross_profit'),
                value: AppFormat.roundedMoney(s.grossProfit),
                color: s.grossProfit < 0 ? AppColors.error : null,
              ),
            if (s.isCash) ...[
              DirectSummaryRow(
                label: t('paid'),
                value: AppFormat.roundedMoney(c.downPaymentValue ?? 0),
                bold: true,
              ),
              if (s.afterDown > 0) ...[
                DirectSummaryRow(
                  label: t('remaining'),
                  value: AppFormat.roundedMoney(s.afterDown),
                  bold: true,
                ),
                DirectSummaryRow(
                  label: t('remainder_date'),
                  value: AppFormat.date(c.firstInstallmentDate),
                  ltrValue: true,
                ),
              ],
            ] else ...[
              DirectSummaryRow(
                label: t('down_payment'),
                value: AppFormat.roundedMoney(c.downPaymentValue ?? 0),
              ),
              DirectSummaryRow(
                label: t('after_down'),
                value: AppFormat.roundedMoney(s.afterDown),
              ),
              DirectSummaryRow(
                label: 'direct_contract.review.profit'.tr(
                  namedArgs: {'rate': AppFormat.number(s.profitRate)},
                ),
                value: AppFormat.roundedMoney(s.profitAmount),
              ),
              DirectSummaryRow(
                label: t('frequency'),
                value: 'direct_contract.review.frequency_value'.tr(
                  namedArgs: {
                    'frequency': c.paymentFrequency.label,
                    'date': AppFormat.date(c.firstInstallmentDate),
                  },
                ),
              ),
            ],
            DirectSummaryRow(
              label: t('total'),
              value: AppFormat.roundedMoney(s.totalAmount),
              weight: FontWeight.w700,
              divider: true,
            ),
            if (!s.isCash)
              DirectSummaryRow(
                label: 'direct_contract.review.installment'.tr(
                  namedArgs: {'count': '${s.count}'},
                ),
                value: AppFormat.roundedMoney(c.installmentAmount),
                bold: true,
                color: AppColors.mainAppColor,
              ),
            if (c.notes.text.trim().isNotEmpty)
              DirectSummaryRow(label: t('notes'), value: c.notes.text.trim()),
          ],
        ),
        const _ServerError(),
      ],
    );
  }
}

class _ServerError extends StatelessWidget {
  const _ServerError();

  @override
  Widget build(BuildContext context) {
    final message = context.select<DirectContractBloc, String?>(
      (bloc) =>
          bloc.state.status == Status.failure ? bloc.state.errorMessage : null,
    );
    if (message == null) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Text(
        message,
        style: AppTextTheme.caption.copyWith(color: AppColors.error),
      ),
    );
  }
}
