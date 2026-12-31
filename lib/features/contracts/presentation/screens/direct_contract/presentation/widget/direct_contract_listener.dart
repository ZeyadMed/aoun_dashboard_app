import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../contract_details/presentation/widget/contract_share_sheet.dart';
import '../logic/direct_contract_bloc.dart';
import '../logic/representative_rate_bloc.dart';
import 'direct_contract_controller.dart';

/// نتيجة الحفظ ونسبة المندوب.
///
/// - الإنشاء: رسالة → طباعة/مشاركة العقد → رجوع (الشاشة اللي قبل بتتحدّث
///   عن طريق `ContractsChangeNotifier`).
/// - التعديل: رسالة → رجوع.
/// - الفشل: الرسالة بتظهر في خطوة المراجعة نفسها (مفيش reset).
class DirectContractListener extends StatelessWidget {
  const DirectContractListener({
    super.key,
    required this.controller,
    required this.child,
  });

  final DirectContractController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DirectContractBloc, DirectContractState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == Status.success,
          listener: _onSaved,
        ),
        BlocListener<RepresentativeRateBloc, RepresentativeRateState>(
          listenWhen: (previous, current) =>
              current.status == Status.success && previous != current,
          listener: (context, state) => controller.applyRepresentativeRate(
            state.metadata['representativeId'] as int,
            state.metadata['rate'] as num?,
          ),
        ),
      ],
      child: child,
    );
  }

  Future<void> _onSaved(BuildContext context, DirectContractState state) async {
    final isEdit = state.metadata['isEdit'] == true;
    final invoiceNumber = state.data?.invoiceNumber;
    final base =
        (isEdit
                ? 'direct_contract.updated_success'
                : 'direct_contract.created_success')
            .tr();
    if (state.metadata['changesIgnored'] == true) {
      AppSnack.warning(context, 'direct_contract.already_saved'.tr());
    } else {
      AppSnack.success(
        context,
        invoiceNumber == null
            ? base
            : 'direct_contract.success_with_invoice'.tr(
                namedArgs: {'message': base, 'number': invoiceNumber},
              ),
      );
    }

    final details = state.metadata['details'];
    if (!isEdit && details is ContractDetails) {
      await ContractShareSheet.show(context, details: details);
    }
    if (!context.mounted) return;

    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.contracts);
    }
  }
}
