import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../representatives/presentation/shared/commission_treasury_field.dart';
import '../../../../../models/purchase_invoice_model.dart';

/// تأكيد مسودة عليها مبلغ مدفوع: اختيار الخزنة اللي هيتخصم منها (الافتراضي
/// الخزنة المحفوظة على الفاتورة). بترجع رقم الخزنة، و`null` لو اتقفلت.
abstract final class ConfirmDraftSheet {
  const ConfirmDraftSheet._();

  static Future<int?> show(
    BuildContext context, {
    required PurchaseInvoiceDetails invoice,
  }) => showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<ContractLookupsBloc>(
      create: (_) => getIt<ContractLookupsBloc>()
        ..add(const LoadContractLookupsEvent({LookupType.treasuries})),
      child: _ConfirmDraftView(invoice: invoice),
    ),
  );
}

class _ConfirmDraftView extends StatefulWidget {
  const _ConfirmDraftView({required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  State<_ConfirmDraftView> createState() => _ConfirmDraftViewState();
}

class _ConfirmDraftViewState extends State<_ConfirmDraftView> {
  final _formKey = GlobalKey<FormState>();
  late int? _treasuryId = widget.invoice.treasuryId;

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.isTablet ? 600 : double.infinity,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 16.h),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetHeader(
                  title: 'purchase_invoices.confirm_title'.tr(),
                  subtitle: invoice.invoiceNumber,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14.h,
                    children: [
                      Text(
                        'purchase_invoices.confirm_paid_body'.tr(
                          namedArgs: {
                            'amount': AppFormat.money(invoice.paidAmount),
                          },
                        ),
                        style: AppTextTheme.body2,
                      ),
                      CommissionTreasuryField(
                        label: 'treasury_common.treasury',
                        selectedId: _treasuryId,
                        amount: invoice.paidAmount,
                        onChanged: (id) => setState(() => _treasuryId = id),
                      ),
                      AppSubmitButton(
                        label: 'purchase_invoices.confirm_action'.tr(),
                        icon: Icons.check_circle_outline,
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          Navigator.of(context).pop(_treasuryId);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
