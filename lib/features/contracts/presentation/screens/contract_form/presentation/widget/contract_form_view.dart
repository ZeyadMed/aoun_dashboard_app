import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_client_ref.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../logic/contract_form_bloc.dart';
import 'contract_form_controller.dart';
import 'contract_form_listener.dart';
import 'contract_form_stepper.dart';

/// الفورم نفسه: بيملك الـ controller، وبيحمّل القوايم، وبيسأل قبل ما
/// يخرج والبيانات متعدّلة.
class ContractFormView extends StatefulWidget {
  const ContractFormView({
    super.key,
    required this.isDirect,
    this.initial,
    this.client,
  });

  final bool isDirect;

  /// العقد في التعديل.
  final ContractDetails? initial;

  /// العميل المحدد مسبقاً في الإنشاء (من شاشة العميل).
  final ContractClientRef? client;

  @override
  State<ContractFormView> createState() => _ContractFormViewState();
}

class _ContractFormViewState extends State<ContractFormView> {
  late final ContractFormController _controller;

  @override
  void initState() {
    super.initState();
    final permissions = getIt<PermissionsService>();

    _controller = ContractFormController(
      isDirect: widget.isDirect,
      canAssign: permissions.canAssignRepresentative,
      canViewCost: permissions.canViewPurchasePrice,
      initial: widget.initial,
      client: widget.client,
    );

    context.read<ContractLookupsBloc>().add(
          LoadContractLookupsEvent({
            if (widget.isDirect)
              LookupType.suppliers
            else ...[
              LookupType.products,
              LookupType.warehouses,
            ],
            LookupType.treasuries,
            if (_controller.canAssign) LookupType.representatives,
          }),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<ContractFormBloc>().add(
          SubmitContractFormEvent(
            _controller.toRequest(),
            contractId: widget.initial?.id,
          ),
        );
  }

  Future<void> _confirmDiscard() async {
    final discard = await AppConfirmDialog.show(
      context,
      title: 'contracts.discard_title'.tr(),
      message: 'contracts.discard_body'.tr(),
      confirmLabel: 'contracts.discard'.tr(),
      cancelLabel: 'contracts.keep_editing'.tr(),
      color: AppColors.warning,
    );
    if (discard && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => PopScope(
        // بعد الحفظ الـ listener بيعمل `pop`/`pushReplacement` مباشرة،
        // والاتنين مش بيعدّوا على `canPop`.
        canPop: !_controller.isDirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmDiscard());
        },
        child: child!,
      ),
      child: ContractFormListener(
        child: ContractFormStepper(
          controller: _controller,
          onSubmit: _submit,
        ),
      ),
    );
  }
}
