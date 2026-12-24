import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../models/purchase_invoice_model.dart';
import 'invoice_extra_section.dart';
import 'invoice_general_section.dart';
import 'invoice_items_section.dart';
import 'invoice_payment_section.dart';
import 'invoice_totals_section.dart';
import 'purchase_invoice_form_bottom_bar.dart';
import 'purchase_invoice_form_controller.dart';

/// الفورم كله: المورد والمخزن والتواريخ، والأصناف، والإجماليات (لايف)،
/// والدفع، والملاحظات والخيارات المتقدمة، والأزرار تحت.
class PurchaseInvoiceFormView extends StatefulWidget {
  const PurchaseInvoiceFormView({
    super.key,
    required this.isDirect,
    this.initial,
    this.supplier,
    this.productId,
  });

  final bool isDirect;
  final PurchaseInvoiceDetails? initial;
  final LookupItem? supplier;

  /// منتج أول صنف في فاتورة مخزنية جديدة.
  final int? productId;

  @override
  State<PurchaseInvoiceFormView> createState() =>
      _PurchaseInvoiceFormViewState();
}

class _PurchaseInvoiceFormViewState extends State<PurchaseInvoiceFormView> {
  final _formKey = GlobalKey<FormState>();
  late final PurchaseInvoiceFormController _controller =
      PurchaseInvoiceFormController(
        isDirect: widget.isDirect,
        isAdmin: getIt<PermissionsService>().canAssignPurchaseRepresentative,
        initial: widget.initial,
        supplierId: widget.supplier?.id,
        productId: widget.productId,
        // من الرابط بس (من غير `extra`) الاسم فاضي لحد ما القايمة تتحمّل.
        supplierName: (widget.supplier?.name.isEmpty ?? true)
            ? null
            : widget.supplier!.name,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: context.contentHorizontalPadding(16.w),
              vertical: 12.h,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14.h,
                children: [
                  if (widget.isDirect) const _DirectInvoiceBanner(),
                  InvoiceGeneralSection(controller: controller),
                  InvoiceItemsSection(controller: controller),
                  InvoiceTotalsSection(controller: controller),
                  InvoicePaymentSection(controller: controller),
                  InvoiceExtraSection(controller: controller),
                ],
              ),
            ),
          ),
        ),
        PurchaseInvoiceFormBottomBar(controller: controller, formKey: _formKey),
      ],
    );
  }
}

/// "الفاتورة المباشرة لا تضيف كميات للمخزن".
class _DirectInvoiceBanner extends StatelessWidget {
  const _DirectInvoiceBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18.sp, color: AppColors.warning),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'purchase_invoices.direct_banner'.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
