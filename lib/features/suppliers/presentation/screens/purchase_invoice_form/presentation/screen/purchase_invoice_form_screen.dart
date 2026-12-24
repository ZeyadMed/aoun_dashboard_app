import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../logic/purchase_invoice_form_bloc.dart';
import '../widget/purchase_invoice_form_listener.dart';
import '../widget/purchase_invoice_form_loader.dart';
import '../widget/purchase_invoice_form_view.dart';
import '../widget/purchase_invoice_not_editable_view.dart';

/// فاتورة شراء: مخزنية أو مباشرة، إنشاء أو تعديل.
///
/// الإنشاء محتاج `PurchaseInvoices.FullAccess`، والتعديل
/// `Suppliers.FullAccess`. في التعديل النوع بيتحدد من الفاتورة نفسها.
class PurchaseInvoiceFormScreen extends StatelessWidget {
  const PurchaseInvoiceFormScreen({
    super.key,
    this.isDirect = false,
    this.supplier,
    this.productId,
    this.invoiceId,
    this.initial,
  });

  final bool isDirect;

  /// المورد المتحدد مسبقاً (من كشف المورد).
  final LookupItem? supplier;

  /// المنتج المتحدد في أول صنف (من "طلب شراء" في تنبيهات المخزون) —
  /// للفاتورة المخزنية الجديدة بس.
  final int? productId;
  final int? invoiceId;
  final PurchaseInvoiceDetails? initial;

  bool get _isEdit => invoiceId != null;

  String get _title {
    final direct = initial?.isDirect ?? isDirect;
    if (_isEdit) {
      return direct
          ? 'purchase_invoices.edit_direct'
          : 'purchase_invoices.edit_stock';
    }
    return direct ? 'purchase_invoices.new_direct' : 'purchase_invoices.new_stock';
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final allowed = _isEdit
        ? permissions.canManageSuppliers
        : permissions.canManagePurchaseInvoices;
    if (!allowed) {
      return Scaffold(
        appBar: CustomAppBar(title: _title),
        body: const NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<PurchaseInvoiceFormBloc>(
          create: (_) => getIt<PurchaseInvoiceFormBloc>(),
        ),
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>()
            ..add(
              LoadContractLookupsEvent({
                LookupType.suppliers,
                LookupType.treasuries,
                if (!(initial?.isDirect ?? isDirect)) ...{
                  LookupType.products,
                  LookupType.warehouses,
                },
                if (permissions.canAssignPurchaseRepresentative)
                  LookupType.representatives,
              }),
            ),
        ),
      ],
      child: PurchaseInvoiceFormListener(
        isEdit: _isEdit,
        child: Scaffold(
          appBar: CustomAppBar(title: _title),
          body: _isEdit
              ? PurchaseInvoiceFormLoader(
                  invoiceId: invoiceId!,
                  initial: initial,
                  builder: _form,
                )
              : _form(null),
        ),
      ),
    );
  }

  Widget _form(PurchaseInvoiceDetails? details) {
    if (details != null && !details.isEditable) {
      return PurchaseInvoiceNotEditableView(invoice: details);
    }
    final direct = details?.isDirect ?? isDirect;
    return PurchaseInvoiceFormView(
      isDirect: direct,
      initial: details,
      supplier: supplier,
      productId: direct || details != null ? null : productId,
    );
  }
}
