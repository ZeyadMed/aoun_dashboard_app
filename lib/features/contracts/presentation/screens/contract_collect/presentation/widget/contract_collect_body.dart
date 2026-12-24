import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../contract_details/presentation/logic/contract_details_bloc.dart';
import '../../data/contract_collect_model_request.dart';
import '../logic/contract_collect_bloc.dart';
import 'collect_blocked_view.dart';
import 'collect_form.dart';
import 'collect_success_view.dart';

/// بيختار اللي يتعرض: التحميل، الخطأ، "مينفعش تحصّل"، الفورم، أو شاشة
/// النجاح بعد الإرسال.
class ContractCollectBody extends StatelessWidget {
  const ContractCollectBody({
    super.key,
    required this.contractId,
    this.initialAmount,
    this.voucherId,
  });

  final int contractId;
  final num? initialAmount;
  final int? voucherId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractCollectBloc, ContractCollectState>(
      buildWhen: (previous, current) =>
          (previous.status == Status.success) !=
          (current.status == Status.success),
      builder: (context, collect) {
        final result = collect.data;
        final draft = context.read<ContractCollectBloc>().draft;

        // النجاح أولاً: التفاصيل بتتحدّث بعده وممكن العقد يبقى مكتمل،
        // وده مش لازم يقلب الشاشة لـ "مينفعش تحصّل".
        if (collect.status == Status.success &&
            result != null &&
            draft != null) {
          return CollectSuccessView(
            receipt: PaymentReceipt(draft: draft, result: result),
          );
        }

        return BlocBuilder<ContractDetailsBloc, ContractDetailsState>(
          builder: (context, state) {
            final details = state.data;

            if (details == null) {
              return state.status == Status.failure
                  ? AppErrorView(
                      message: state.errorMessage ?? 'common.error'.tr(),
                      onRetry: () => context
                          .read<ContractDetailsBloc>()
                          .add(LoadContractDetailsEvent(contractId)),
                    )
                  : const Center(child: CircularProgressIndicator.adaptive());
            }

            return _content(details);
          },
        );
      },
    );
  }

  Widget _content(ContractDetails details) {
    final id = voucherId;

    // ─── تعديل دفعة ──────────────────────────────────────────
    if (id != null) {
      final payment = details.paymentById(id);
      if (payment == null) {
        return CollectBlockedView(
          message: 'installments.blocked.payment_not_found'.tr(),
        );
      }
      if (!payment.canEdit) {
        return CollectBlockedView(
          message: 'installments.blocked.payment_not_editable'.tr(),
        );
      }
      return CollectForm(details: details, payment: payment);
    }

    // ─── تحصيل جديد ──────────────────────────────────────────
    if (details.contract.status != ContractStatus.active) {
      return CollectBlockedView(message: 'installments.blocked.closed'.tr());
    }
    if (!details.canCollect) {
      return CollectBlockedView(
        message: 'installments.blocked.fully_paid'.tr(),
      );
    }
    return CollectForm(details: details, initialAmount: initialAmount);
  }
}
