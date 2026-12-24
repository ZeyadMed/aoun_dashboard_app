import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../logic/settlement_details_bloc.dart';
import '../widget/settlement_view.dart';

/// تفاصيل تسوية (من السجل، أو من الكشف، أو بعد التنفيذ على طول بـ
/// [justRan] و[initial]).
class SettlementDetailsScreen extends StatelessWidget {
  const SettlementDetailsScreen({
    super.key,
    required this.settlementId,
    this.initial,
    this.justRan = false,
  });

  final int settlementId;
  final ProfitSettlement? initial;
  final bool justRan;

  static const _title = 'shareholders.settlement_details_title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<SettlementDetailsBloc>(
      create: (_) {
        final bloc = getIt<SettlementDetailsBloc>(
          param1: settlementId,
          param2: initial,
        );
        if (initial == null) bloc.add(const LoadSettlementDetailsEvent());
        return bloc;
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: _title),
        body: BlocBuilder<SettlementDetailsBloc, SettlementDetailsState>(
          builder: (context, state) {
            final settlement = state.data;
            if (settlement != null) {
              return SettlementView(settlement: settlement, justRan: justRan);
            }
            if (state.status == Status.failure) {
              return AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => context.read<SettlementDetailsBloc>().add(
                  const LoadSettlementDetailsEvent(),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator.adaptive());
          },
        ),
      ),
    );
  }
}
