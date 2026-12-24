import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/logic/profit_actions_bloc.dart';

/// بعد التنفيذ: التسوية بتفتح تفاصيلها ببانر النجاح، والرسملة بتفتح شاشة
/// النتيجة — مكان المعاينة (عشان الرجوع ميرجعش لمعاينة قديمة).
class ProfitRunListener extends StatelessWidget {
  const ProfitRunListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfitActionsBloc, ProfitActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == Status.failure) {
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          return;
        }
        if (state.status != Status.success) return;

        final result = context.read<ProfitActionsBloc>().settlement;
        if (result == null) {
          AppSnack.success(context, 'shareholders.run_done'.tr());
          context.pop();
          return;
        }
        final id = result.id;
        if (result.kind == ProfitRunKind.settlement && id != null) {
          context.pushReplacement(
            AppRouter.profitSettlementPath(id, justRan: true),
            extra: result,
          );
        } else {
          context.pushReplacement(
            AppRouter.capitalizationResult,
            extra: result,
          );
        }
      },
      child: child,
    );
  }
}
