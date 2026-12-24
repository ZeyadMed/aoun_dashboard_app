import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../../../representatives/presentation/shared/commission_treasury_field.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_option_sheet.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_representative_options.dart';
import 'purchase_invoice_form_controller.dart';

/// "المدفوع الآن" (لا شيء / كامل المبلغ)، والخزنة لو فيه مبلغ مدفوع،
/// و"تسجيل باسم" للأدمن.
class InvoicePaymentSection extends StatelessWidget {
  const InvoicePaymentSection({super.key, required this.controller});

  final PurchaseInvoiceFormController controller;

  String? _validatePaid(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return null;
    if (value < 0) return 'contracts.validation.non_negative'.tr();
    if (controller.paidExceedsTotal) {
      return 'purchase_invoices.paid_exceeds'.tr(
        namedArgs: {'max': AppFormat.money(controller.totals.totalAmount)},
      );
    }
    return null;
  }

  /// الخزنة مطلوبة لو فيه مدفوع، إلا في "حفظ كمسودة".
  String? _validateTreasury(int? id) {
    if (id != null || controller.submittingDraft) return null;
    return 'common.required_field'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final paid = controller.paidAmount;
        return AppFormSection(
          title: 'purchase_invoices.payment_section'.tr(),
          icon: Icons.payments_outlined,
          children: [
            AppFormField(
              label: 'purchase_invoices.paid_now',
              controller: controller.paid,
              validator: _validatePaid,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: AppInputFormatters.decimal(),
              prefixIcon: Icons.payments_outlined,
            ),
            Wrap(
              spacing: 8.w,
              runSpacing: 4.h,
              children: [
                ActionChip(
                  label: Text(
                    'purchase_invoices.pay_none'.tr(),
                    style: AppTextTheme.caption,
                  ),
                  onPressed: () => controller.setPaid(0),
                ),
                ActionChip(
                  label: Text(
                    'purchase_invoices.pay_full'.tr(),
                    style: AppTextTheme.caption,
                  ),
                  onPressed: () =>
                      controller.setPaid(controller.totals.totalAmount),
                ),
              ],
            ),
            if (paid > 0)
              CommissionTreasuryField(
                label: 'treasury_common.treasury',
                selectedId: controller.treasuryId,
                amount: paid,
                // في التعديل المدفوع القديم بيرجع لخزنته الأول.
                refundTreasuryId: controller.initial?.treasuryId,
                refundAmount: controller.initial?.paidAmount ?? 0,
                validator: _validateTreasury,
                onChanged: (id) =>
                    controller.update(() => controller.treasuryId = id),
              ),
            if (controller.isAdmin) _RepresentativeField(controller: controller),
          ],
        );
      },
    );
  }
}

/// "تسجيل باسم": الإدارة (0) أو مندوب.
class _RepresentativeField extends StatelessWidget {
  const _RepresentativeField({required this.controller});

  final PurchaseInvoiceFormController controller;

  Future<void> _pick(BuildContext context) async {
    final lookups = context.read<ContractLookupsBloc>();
    final option = await FinanceOptionSheet.show(
      context,
      title: 'purchase_invoices.register_as'.tr(),
      selectedId: controller.representativeId ?? 0,
      loading: lookups.state.status == Status.loading,
      options: [
        for (final r in financeRepresentativeOptions(lookups.state.data))
          FinanceOption(r.id, r.name),
      ],
    );
    if (option == null) return;
    controller.update(() => controller.representativeId = option.id ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select<ContractLookupsBloc, String>(
      (bloc) => financeRepresentativeName(
        bloc.state.data,
        controller.representativeId,
        fallback: controller.initial?.representativeName,
      ),
    );
    return PickerFieldBox(
      label: 'purchase_invoices.register_as'.tr(),
      value: name,
      hint: 'contracts.choose'.tr(),
      icon: Icons.badge_outlined,
      onTap: () => _pick(context),
    );
  }
}
