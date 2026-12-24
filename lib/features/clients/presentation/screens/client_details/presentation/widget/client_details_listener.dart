import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../contracts/models/contract_change.dart';
import '../logic/client_actions_bloc.dart';
import '../logic/client_collect_bloc.dart';
import '../logic/client_contracts_bloc.dart';
import '../logic/client_details_bloc.dart';
import '../logic/client_statement_bloc.dart';
import '../../../../../../../core/widgets/widgets.dart';
import 'collect_contract_picker_sheet.dart';

/// الرسايل والتنقّل الناتجة عن أكشنز العميل وتحديث البيانات.
///
/// وكمان بيسمع لتغييرات العقود ([ContractsChangeNotifier]): لما عقد
/// للعميل ده يتعمل أو يتعدّل أو يتلغي أو يتحذف (من الفورم أو التفاصيل)،
/// العقود والإحصائيات وكشف الحساب بيتحدّثوا من غير ما الشاشة تفضى.
class ClientDetailsListener extends StatefulWidget {
  const ClientDetailsListener({
    super.key,
    required this.clientId,
    required this.child,
  });

  final int clientId;
  final Widget child;

  @override
  State<ClientDetailsListener> createState() => _ClientDetailsListenerState();
}

class _ClientDetailsListenerState extends State<ClientDetailsListener> {
  late final StreamSubscription<ContractChange> _contractsSub;

  @override
  void initState() {
    super.initState();
    _contractsSub = getIt<ContractsChangeNotifier>()
        .changes
        // `null` = العميل مش معروف (طلب عميل اتحوّل) — نحدّث احتياطي.
        .where((change) =>
            change.clientId == null || change.clientId == widget.clientId)
        .listen((_) => _refresh());
  }

  @override
  void dispose() {
    unawaited(_contractsSub.cancel());
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    final clientId = widget.clientId;
    context
        .read<ClientContractsBloc>()
        .add(LoadClientContractsEvent(clientId, reset: false));
    context.read<ClientStatementBloc>().add(LoadClientStatementEvent(clientId));
    context
        .read<ClientDetailsBloc>()
        .add(LoadClientDetailsEvent(clientId, silent: true));
  }

  void _onAction(BuildContext context, ClientActionsState state) {
    final action = state.data;

    if (state.status == Status.failure) {
      // خطأ كلمة المرور بيتعرض جوه الـ sheet نفسها.
      if (action == ClientAction.changePassword) return;
      AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
      return;
    }

    if (state.status != Status.success) return;

    switch (action) {
      case ClientAction.toggleActive:
        final isActive = state.metadata['isActive'] == true;
        AppSnack.success(
          context,
          (isActive ? 'clients.activated' : 'clients.deactivated').tr(),
        );

      case ClientAction.changePassword:
        AppSnack.success(context, 'clients.password_changed'.tr());

      case ClientAction.delete:
        AppSnack.success(context, 'clients.deleted_success'.tr());
        // الليستة بتشيل العميل لوحدها عن طريق ClientsChangeNotifier.
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRouter.clients);
        }

      case null:
        break;
    }
  }

  /// زرار "تحصيل" على مستوى العميل: مفيش عقد نشط → رسالة، عقد واحد →
  /// شاشة التحصيل على طول، أكتر → يختار العقد الأول.
  Future<void> _onCollect(BuildContext context, ClientCollectState state) async {
    if (state.status == Status.failure) {
      AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
      return;
    }
    if (state.status != Status.success) return;

    final contracts = state.data ?? const [];
    if (contracts.isEmpty) {
      AppSnack.info(context, 'installments.no_active_contracts'.tr());
      return;
    }

    final contract = contracts.length == 1
        ? contracts.first
        : await CollectContractPickerSheet.show(context, contracts: contracts);
    if (contract == null || !context.mounted) return;

    await context.push(AppRouter.contractCollectPath(contract.id));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ClientCollectBloc, ClientCollectState>(
          listenWhen: (previous, current) =>
              previous.status != current.status,
          listener: _onCollect,
        ),
        BlocListener<ClientActionsBloc, ClientActionsState>(
          listenWhen: (previous, current) =>
              previous.status != current.status,
          listener: _onAction,
        ),
        // التحديث بالسحب فشل والبيانات القديمة لسه ظاهرة.
        BlocListener<ClientDetailsBloc, ClientDetailsState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == Status.failure &&
              current.data != null,
          listener: (context, state) => AppSnack.error(
            context,
            state.errorMessage ?? 'common.error'.tr(),
          ),
        ),
      ],
      child: widget.child,
    );
  }
}
