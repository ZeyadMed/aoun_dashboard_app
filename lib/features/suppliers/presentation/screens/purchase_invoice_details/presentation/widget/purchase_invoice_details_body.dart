import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/purchase_invoice_details_bloc.dart';
import 'purchase_invoice_bottom_actions.dart';
import 'purchase_invoice_contract_banner.dart';
import 'purchase_invoice_details_menu.dart';
import 'purchase_invoice_header_card.dart';
import 'purchase_invoice_items_section.dart';

/// رأس الفاتورة، وشريط العقد لو مربوطة، والأسطر والإجماليات، والأزرار تحت
/// حسب الحالة.
class PurchaseInvoiceDetailsBody extends StatelessWidget {
  const PurchaseInvoiceDetailsBody({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<PurchaseInvoiceDetailsBloc>()
      ..add(const LoadPurchaseInvoiceDetailsEvent(silent: true));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchaseInvoiceDetailsBloc, PurchaseInvoiceDetailsState>(
      builder: (context, state) {
        final invoice = state.data;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'purchase_invoices.details_title',
            actions: [
              if (invoice != null) PurchaseInvoiceDetailsMenu(invoice: invoice),
            ],
          ),
          bottomNavigationBar: invoice == null
              ? null
              : PurchaseInvoiceBottomActions(invoice: invoice),
          body: invoice == null
              ? (state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<PurchaseInvoiceDetailsBloc>()
                            .add(const LoadPurchaseInvoiceDetailsEvent()),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()))
              : RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.contentHorizontalPadding(16.w),
                      vertical: 12.h,
                    ),
                    children: [
                      if (invoice.isLinkedToContract) ...[
                        PurchaseInvoiceContractBanner(
                          contractId: invoice.contractId!,
                        ),
                        SizedBox(height: 12.h),
                      ],
                      PurchaseInvoiceHeaderCard(invoice: invoice),
                      SizedBox(height: 12.h),
                      PurchaseInvoiceItemsSection(invoice: invoice),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
