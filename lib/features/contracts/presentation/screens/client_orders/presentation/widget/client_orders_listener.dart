import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/client_order_actions_bloc.dart';
import '../logic/client_orders_bloc.dart';

/// نتايج الرفض والتحويل على الليستة، ورسايل الخطأ.
///
/// نتيجة التحويل (الـ dialog بأرقام العقود) وخطأه بيتعرضوا من شاشة
/// التحويل نفسها — هنا بنحدّث حالة الطلب في الليستة بس.
class ClientOrdersListener extends StatelessWidget {
  const ClientOrdersListener({super.key, required this.child});

  final Widget child;

  void _onAction(BuildContext context, ClientOrderActionsState state) {
    final orderId = state.metadata['orderId'];
    final action = state.data;

    switch (state.status) {
      case Status.success when orderId is int:
        final newStatus = action == ClientOrderAction.reject
            ? ClientOrderStatus.rejected
            : ClientOrderStatus.accepted;
        context
            .read<ClientOrdersBloc>()
            .add(ClientOrderStatusChangedEvent(orderId, newStatus));
        if (action == ClientOrderAction.reject) {
          AppSnack.success(context, 'client_orders.rejected_success'.tr());
        }

      case Status.failure when action == ClientOrderAction.reject:
        AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());

      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ClientOrderActionsBloc, ClientOrderActionsState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onAction,
        ),
        // التحديث بالسحب فشل والليستة القديمة لسه ظاهرة.
        BlocListener<ClientOrdersBloc, ClientOrdersState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == Status.failure &&
              (current.data?.data.isNotEmpty ?? false),
          listener: (context, state) => AppSnack.error(
            context,
            state.errorMessage ?? 'common.error'.tr(),
          ),
        ),
      ],
      child: child,
    );
  }
}
