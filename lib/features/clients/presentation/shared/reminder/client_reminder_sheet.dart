import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/enum/status.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../shareholders/presentation/shared/sheet_frame.dart';
import 'client_reminder_group.dart';
import 'client_reminder_message.dart';
import 'client_reminders_bloc.dart';

/// شيت التذكير بالواتساب: لكل مندوب لوحده رسالة بإجمالي المتأخرات، ورسالة
/// لكل عقد بالمتأخر والمتبقي.
class ClientReminderSheet extends StatelessWidget {
  const ClientReminderSheet._({required this.clientId, this.contractId});

  final int clientId;

  /// لو موجود، الشيت بيعرض العقد ده بس.
  final int? contractId;

  static Future<void> show(
    BuildContext context, {
    required int clientId,
    int? contractId,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<ClientRemindersBloc>(
      create: (_) => getIt<ClientRemindersBloc>()
        ..add(LoadClientRemindersEvent(clientId, contractId: contractId)),
      child: ClientReminderSheet._(clientId: clientId, contractId: contractId),
    ),
  );

  static Future<void> _send(
    BuildContext context,
    String phone,
    String message,
  ) async {
    final ok = await AppLauncher.whatsapp(phone, message: message);
    if (!ok && context.mounted) {
      AppSnack.error(context, 'common.app_not_installed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRemindersBloc, ClientRemindersState>(
      builder: (context, state) {
        final reminders = state.data;

        return SheetFrame(
          title: 'client_reminder.title'.tr(),
          subtitle: reminders?.clientName,
          children: switch (state.status) {
            Status.failure => [
              AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => context.read<ClientRemindersBloc>().add(
                  LoadClientRemindersEvent(clientId, contractId: contractId),
                ),
              ),
            ],
            Status.success when reminders!.groups.isEmpty => [
              AppEmptyView(
                title: 'client_reminder.empty_title'.tr(),
                subtitle: 'client_reminder.empty_sub'.tr(),
                icon: Icons.check_circle_outline,
              ),
            ],
            Status.success => [
              for (final group in reminders!.groups)
                ClientReminderGroup(
                  group: group,
                  showTotal: contractId == null,
                  onSendTotal: () => _send(
                    context,
                    reminders.phone,
                    ClientReminderMessage.total(
                      clientName: reminders.clientName,
                      group: group,
                    ),
                  ),
                  onSendContract: (contract) => _send(
                    context,
                    reminders.phone,
                    ClientReminderMessage.contract(
                      clientName: reminders.clientName,
                      contract: contract,
                    ),
                  ),
                ),
            ],
            _ => [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 40.h),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ],
          },
        );
      },
    );
  }
}
