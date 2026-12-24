import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import 'contract_form_controller.dart';
import 'contract_payment_summary.dart';

/// مراجعة العقد قبل الحفظ — كل اللي اتدخل في الخطوات في كارت واحد.
class ContractReviewCard extends StatelessWidget {
  const ContractReviewCard({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final lookups = context.select<ContractLookupsBloc, ContractLookups>(
      (bloc) => bloc.state.data ?? const ContractLookups(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.fact_check_outlined,
              size: 18.sp,
              color: AppColors.mainAppColor,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                'contracts.review_title'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        AppInfoCard(rows: _rows(lookups)),
      ],
    );
  }

  List<AppInfoRowData> _rows(ContractLookups lookups) {
    final c = controller;
    final calc = c.calculation;
    final isCash = c.paymentType.isCash;
    final client = c.client;

    return [
      AppInfoRowData(
        Icons.person_outline,
        'contracts.client'.tr(),
        client == null
            ? '-'
            : (client.name.isEmpty
                ? 'contracts.client_no'.tr(namedArgs: {'id': '${client.id}'})
                : client.name),
      ),
      AppInfoRowData(
        Icons.receipt_long_outlined,
        'contracts.contract_type'.tr(),
        [
          c.paymentType.label,
          (c.isDirect ? 'contracts.type_direct' : 'contracts.type_warehouse')
              .tr(),
        ].join(' · '),
      ),
      AppInfoRowData(
        Icons.event_outlined,
        'contracts.sale_date'.tr(),
        AppFormat.date(c.saleDate),
      ),
      AppInfoRowData(
        Icons.inventory_2_outlined,
        'contracts.items'.tr(),
        _itemsText(lookups),
      ),
      AppInfoRowData(
        Icons.sell_outlined,
        (isCash ? 'contracts.price' : 'contracts.cash_price').tr(),
        AppFormat.money(c.cashPriceValue),
      ),
      if (isCash) ...[
        AppInfoRowData(
          Icons.savings_outlined,
          'contracts.paid_now'.tr(),
          AppFormat.money(c.paidNowValue),
        ),
        if (calc.remaining > 0)
          AppInfoRowData(
            Icons.event_available_outlined,
            'contracts.remaining'.tr(),
            'contracts.remainder_on'.tr(
              namedArgs: {
                'amount': AppFormat.money(calc.remaining),
                'date': AppFormat.date(c.remainderDate),
              },
            ),
          ),
      ] else ...[
        AppInfoRowData(
          Icons.savings_outlined,
          'contracts.down_payment'.tr(),
          AppFormat.money(c.downPaymentValue),
        ),
        AppInfoRowData(
          Icons.calendar_month_outlined,
          'contracts.installments'.tr(),
          [
            installmentPlanText(calc, c.installmentsCountValue),
            c.frequency.label,
          ].join(' · '),
        ),
        AppInfoRowData(
          Icons.event_available_outlined,
          'contracts.first_installment'.tr(),
          AppFormat.date(c.firstInstallmentDate),
        ),
      ],
      AppInfoRowData(
        Icons.account_balance_outlined,
        'contracts.treasury'.tr(),
        lookups.nameOf(LookupType.treasuries, c.treasuryId) ??
            (c.treasuryId == null ? '-' : '#${c.treasuryId}'),
      ),
      if (c.canAssign)
        AppInfoRowData(
          Icons.badge_outlined,
          'contracts.representative'.tr(),
          lookups.nameOf(LookupType.representatives, c.representativeId) ??
              _representativeFallback(),
        ),
      if (c.isDirect) ...[
        AppInfoRowData(
          Icons.storefront_outlined,
          'contracts.supplier'.tr(),
          lookups.nameOf(LookupType.suppliers, c.supplierId) ??
              c.initial?.supplier?.fullName ??
              'contracts.none'.tr(),
        ),
        if (c.withInvoice)
          AppInfoRowData(
            Icons.receipt_outlined,
            'contracts.supplier_invoice'.tr(),
            'contracts.invoice_summary'.tr(
              namedArgs: {
                'total': AppFormat.money(c.totalCost),
                'paid': AppFormat.money(c.invoicePaidValue),
              },
            ),
          ),
      ],
      AppInfoRowData(
        Icons.functions,
        'contracts.total'.tr(),
        AppFormat.money(calc.total),
        valueColor: AppColors.mainAppColor,
      ),
    ];
  }

  /// "تلاجة × 2، غسالة".
  String _itemsText(ContractLookups lookups) {
    final names = <String>[];
    for (final item in controller.items) {
      final name = _itemName(item, lookups);
      if (name.isEmpty) continue;
      final quantity = item.quantityValue;
      names.add(quantity == 1 ? name : '$name × ${AppFormat.number(quantity)}');
    }
    return names.isEmpty ? '-' : names.join('، ');
  }

  String _itemName(ContractItemDraft item, ContractLookups lookups) {
    if (controller.isDirect) return item.productName.text.trim();
    return lookups.nameOf(LookupType.products, item.productId) ??
        controller.initial?.items
            .where((line) => line.productId == item.productId)
            .firstOrNull
            ?.productName ??
        '';
  }

  String _representativeFallback() {
    final id = controller.representativeId;
    if (id == null || id == 0) return 'contracts.management'.tr();
    return controller.initial?.representative?.fullName ?? '#$id';
  }
}
