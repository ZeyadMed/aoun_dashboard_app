import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../direct_supplier_invoice/data/direct_invoice_args.dart';
import '../../data/direct_contract_model_request.dart';
import '../logic/direct_contract_bloc.dart';
import '../logic/direct_contract_lookups_bloc.dart';
import '../logic/representative_rate_bloc.dart';
import 'direct_client_step.dart';
import 'direct_contract_controller.dart';
import 'direct_contract_listener.dart';
import 'direct_contract_loader.dart';
import 'direct_contract_nav_bar.dart';
import 'direct_contract_stepper.dart';
import 'direct_items_step.dart';
import 'direct_payment_step.dart';
import 'direct_review_step.dart';

/// الـ wizard: بيملك الـ controller، وبيحمّل القوايم مرة واحدة، وبيمنع
/// الرجوع أثناء الحفظ أو التحميل.
class DirectContractView extends StatefulWidget {
  const DirectContractView({super.key, this.initial, this.clientId});

  /// العقد في التعديل.
  final ContractDetails? initial;

  /// العميل المحدد مسبقاً في الإنشاء (من شاشة العميل).
  final int? clientId;

  @override
  State<DirectContractView> createState() => _DirectContractViewState();
}

class _DirectContractViewState extends State<DirectContractView> {
  late final DirectContractController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DirectContractController(
      isAdmin: getIt<PermissionsService>().canAssignRepresentative,
      initial: widget.initial,
      clientId: widget.clientId,
      onRepresentativeSelected: (id) => context
          .read<RepresentativeRateBloc>()
          .add(FetchRepresentativeRateEvent(id)),
    );
    // كل مرة الشاشة تتفتح: من السيرفر (الخزن/الموردين ممكن يكونوا اتغيّروا).
    context.read<DirectContractLookupsBloc>().add(
      const LoadDirectContractLookupsEvent(refresh: true),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _submitting =>
      context.read<DirectContractBloc>().state.status == Status.loading;

  void _next() {
    FocusScope.of(context).unfocus();
    if (_controller.isLastStep) {
      _submit();
      return;
    }
    final message = _controller.next();
    if (message != null) {
      AppSnack.error(context, message);
      return;
    }
    _maybeOpenInvoice();
  }

  void _goTo(int index) {
    if (_submitting || index > _controller.maxReached) return;
    FocusScope.of(context).unfocus();
    _controller.goTo(index);
    _maybeOpenInvoice();
  }

  /// أول مرة نوصل للأصناف في الإنشاء ومفيش أصناف → الفاتورة تلقائي.
  void _maybeOpenInvoice() {
    if (!_controller.consumeInvoicePrompt()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openInvoice());
    });
  }

  Future<void> _openInvoice() async {
    final c = _controller;
    final draft = await context.push<SupplierInvoiceDraft>(
      AppRouter.directContractInvoice,
      extra: DirectInvoiceArgs(
        seed: c.invoiceSeed,
        isEditDraft: c.invoiceDraft != null,
        supplierId: c.supplierId,
        saleDate: c.dateOfSale,
      ),
    );
    if (draft == null || !mounted) return;
    c.applyInvoiceDraft(draft);
    AppSnack.success(context, 'direct_contract.invoice_attached'.tr());
  }

  void _submit() {
    final problem = _controller.validateAll();
    if (problem != null) {
      _controller.goTo(problem.step.index);
      AppSnack.error(context, problem.message);
      return;
    }
    context.read<DirectContractBloc>().add(
      SubmitDirectContractEvent(
        _controller.toRequest(),
        contractId: _controller.contractId,
      ),
    );
  }

  Future<void> _close() async {
    if (_controller.isDirty) {
      final discard = await AppConfirmDialog.show(
        context,
        title: 'contracts.discard_title'.tr(),
        message: 'contracts.discard_body'.tr(),
        confirmLabel: 'contracts.discard'.tr(),
        cancelLabel: 'contracts.keep_editing'.tr(),
        color: AppColors.warning,
      );
      if (!discard || !mounted) return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.select<DirectContractBloc, bool>(
      (bloc) => bloc.state.status == Status.loading,
    );
    final loading = context.select<DirectContractLookupsBloc, bool>(
      (bloc) =>
          bloc.state.status == Status.loading ||
          bloc.state.status == Status.initial,
    );

    return DirectContractListener(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final c = _controller;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop || submitting || loading) return;
              unawaited(_close());
            },
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: context.isTablet
                              ? AppBreakpoints.maxContentWidth
                              : double.infinity,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DirectContractStepper(
                              current: c.stepIndex,
                              maxReached: c.maxReached,
                              enabled: !submitting,
                              onTap: _goTo,
                            ),
                            SizedBox(height: 16.h),
                            if (loading)
                              const DirectContractLoader(
                                message: 'direct_contract.loading_lookups',
                              )
                            else
                              _step(c),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                DirectContractNavBar(
                  showBack: c.stepIndex > 0,
                  isLast: c.isLastStep,
                  isEdit: c.isEdit,
                  submitting: submitting,
                  loading: loading,
                  onCancel: () {
                    if (!loading) unawaited(_close());
                  },
                  onBack: () => c.goTo(c.stepIndex - 1),
                  onNext: _next,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _step(DirectContractController c) => switch (c.step) {
    DirectContractStep.client => DirectClientStep(controller: c),
    DirectContractStep.items => DirectItemsStep(
      controller: c,
      onOpenInvoice: _openInvoice,
    ),
    DirectContractStep.payment => DirectPaymentStep(controller: c),
    DirectContractStep.review => DirectReviewStep(controller: c),
  };
}
