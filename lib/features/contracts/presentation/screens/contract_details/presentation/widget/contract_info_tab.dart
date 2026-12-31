import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';

/// تبويب "بيانات العقد": السعر والمقدم والفايدة والأقساط والعمولة
/// (للأدمن) والملاحظات، وللعقد المباشر المورد وفاتورته.
class ContractInfoTab extends StatelessWidget {
  const ContractInfoTab({super.key, required this.details});

  final ContractDetails details;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final supplier = details.supplier;
    final invoice = details.supplierInvoice;

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 12.h, horizontal, 0),
      sliver: SliverList.list(
        children: [
          AppInfoCard(rows: _contractRows()),
          if (supplier != null) ...[
            SizedBox(height: 16.h),
            _SectionTitle(title: 'contracts.supplier'.tr()),
            AppInfoCard(
              rows: [
                AppInfoRowData(
                  Icons.storefront_outlined,
                  'contracts.supplier_name'.tr(),
                  supplier.fullName,
                ),
                if (supplier.phoneNumber.isNotEmpty)
                  AppInfoRowData(
                    Icons.phone_outlined,
                    'contracts.phone'.tr(),
                    AppFormat.phone(supplier.phoneNumber),
                    isLtr: true,
                  ),
                AppInfoRowData(
                  Icons.account_balance_wallet_outlined,
                  'contracts.supplier_owed'.tr(),
                  AppFormat.money(supplier.amountOwed),
                ),
              ],
            ),
          ],
          if (invoice != null) ...[
            SizedBox(height: 16.h),
            _SectionTitle(title: 'contracts.supplier_invoice'.tr()),
            AppInfoCard(
              rows: [
                AppInfoRowData(
                  Icons.tag,
                  'contracts.invoice_number'.tr(),
                  invoice.invoiceNumber,
                  isLtr: true,
                ),
                AppInfoRowData(
                  Icons.receipt_outlined,
                  'contracts.invoice_total'.tr(),
                  AppFormat.money(invoice.totalAmount),
                ),
                AppInfoRowData(
                  Icons.payments_outlined,
                  'contracts.invoice_paid'.tr(),
                  AppFormat.money(invoice.paidAmount),
                ),
                AppInfoRowData(
                  Icons.pending_actions_outlined,
                  'contracts.invoice_remaining'.tr(),
                  AppFormat.money(invoice.totalAmount - invoice.paidAmount),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<AppInfoRowData> _contractRows() {
    final contract = details.contract;
    final isCash = contract.paymentType.isCash;
    final showCommission = getIt<PermissionsService>().canViewCommission &&
        contract.representativeCommission != null;

    return [
      AppInfoRowData(
        Icons.sell_outlined,
        'contracts.cash_price'.tr(),
        AppFormat.money(contract.cashPrice),
      ),
      AppInfoRowData(
        Icons.savings_outlined,
        (isCash ? 'contracts.paid_now' : 'contracts.down_payment').tr(),
        AppFormat.money(contract.downPayment),
      ),
      if (!isCash) ...[
        AppInfoRowData(
          Icons.percent,
          'contracts.profit_rate'.tr(),
          AppFormat.percent(contract.profitRate),
        ),
        AppInfoRowData(
          Icons.format_list_numbered,
          'contracts.installments_count'.tr(),
          AppFormat.integer(contract.installmentsCount),
        ),
        AppInfoRowData(
          Icons.payments_outlined,
          'contracts.installment_amount'.tr(),
          AppFormat.money(contract.installmentAmount),
        ),
        AppInfoRowData(
          Icons.repeat,
          'contracts.payment_frequency'.tr(),
          contract.paymentFrequency.label,
        ),
      ],
      if (contract.firstInstallmentDate != null &&
          (!isCash || details.installments.isNotEmpty))
        AppInfoRowData(
          Icons.event_outlined,
          (isCash ? 'contracts.remainder_date' : 'contracts.first_installment')
              .tr(),
          AppFormat.date(contract.firstInstallmentDate),
        ),
      if (showCommission)
        AppInfoRowData(
          Icons.workspace_premium_outlined,
          'contracts.commission'.tr(),
          contract.representativeCommissionPercent == null
              ? AppFormat.money(contract.representativeCommission)
              : '${AppFormat.money(contract.representativeCommission)} '
                  '(${AppFormat.percent(contract.representativeCommissionPercent)})',
          // العمولة ممكن تطلع بالسالب لو العقد خسران.
          valueColor: contract.representativeCommission! < 0
              ? AppColors.error
              : null,
        ),
      if (contract.createdAt != null)
        AppInfoRowData(
          Icons.history,
          'contracts.created_at'.tr(),
          AppFormat.dateTime(contract.createdAt),
        ),
      if (contract.notes != null)
        AppInfoRowData(Icons.notes, 'contracts.notes'.tr(), contract.notes!),
    ];
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: AppTextTheme.body2.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.mainAppColor,
        ),
      ),
    );
  }
}
