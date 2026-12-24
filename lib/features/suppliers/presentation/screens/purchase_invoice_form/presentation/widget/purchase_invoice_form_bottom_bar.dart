import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../logic/purchase_invoice_form_bloc.dart';
import 'purchase_invoice_form_controller.dart';

/// المخزنية: "حفظ كمسودة" + "حفظ وتأكيد" (بتأكيد بيوضح أثر المخزن
/// والخزنة). المباشرة: "حفظ" واحد (بتأكيد لو فيه مبلغ مدفوع).
class PurchaseInvoiceFormBottomBar extends StatelessWidget {
  const PurchaseInvoiceFormBottomBar({
    super.key,
    required this.controller,
    required this.formKey,
  });

  final PurchaseInvoiceFormController controller;
  final GlobalKey<FormState> formKey;

  Future<void> _submit(BuildContext context, {required bool draft}) async {
    FocusScope.of(context).unfocus();
    controller.submittingDraft = draft;
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (!draft) {
      final message = _confirmMessage(context);
      if (message != null) {
        final ok = await AppConfirmDialog.show(
          context,
          title: 'purchase_invoices.save_confirm'.tr(),
          message: message,
          confirmLabel: 'purchase_invoices.save_confirm_action'.tr(),
          color: AppColors.mainAppColor,
        );
        if (!ok || !context.mounted) return;
      }
    }

    context.read<PurchaseInvoiceFormBloc>().add(
      SubmitPurchaseInvoiceEvent(
        controller.toRequest(isDraft: draft),
        invoiceId: controller.initial?.id,
      ),
    );
  }

  /// "سيتم إضافة الكميات إلى «المخزن» وخصم X من «الخزنة»". `null` = مفيش
  /// أثر يستاهل تأكيد (مباشرة من غير مدفوع).
  String? _confirmMessage(BuildContext context) {
    final lookups = context.read<ContractLookupsBloc>().state.data;
    final paid = controller.paidAmount;
    final treasury =
        lookups?.nameOf(LookupType.treasuries, controller.treasuryId) ?? '';
    final parts = <String>[
      if (!controller.isDirect)
        'purchase_invoices.save_confirm_stock'.tr(
          namedArgs: {
            'warehouse':
                lookups?.nameOf(LookupType.warehouses, controller.warehouseId) ??
                controller.warehouseName ??
                '',
          },
        ),
      if (paid > 0)
        'purchase_invoices.save_confirm_money'.tr(
          namedArgs: {'amount': AppFormat.money(paid), 'treasury': treasury},
        ),
    ];
    return parts.isEmpty ? null : parts.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<PurchaseInvoiceFormBloc, bool>(
      (bloc) => bloc.state.status == Status.loading,
    );
    // مسودة موجودة بتفضل تتحفظ كمسودة؛ المتأكدة مفيهاش زرار مسودة.
    final canDraft =
        !controller.isDirect && (controller.initial?.isDraft ?? true);

    return Material(
      color: AppColors.bgPrimary,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isTablet ? 600 : double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Row(
                spacing: 10.w,
                children: [
                  if (canDraft)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: loading
                            ? null
                            : () => _submit(context, draft: true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.mainAppColor,
                          side: const BorderSide(color: AppColors.mainAppColor),
                          minimumSize: Size.fromHeight(48.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'purchase_invoices.save_draft'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.button.copyWith(
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    flex: canDraft ? 2 : 1,
                    child: AppSubmitButton(
                      label: controller.isDirect
                          ? 'purchase_invoices.save'.tr()
                          : 'purchase_invoices.save_confirm'.tr(),
                      loading: loading,
                      icon: Icons.check,
                      onPressed: () => _submit(context, draft: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
