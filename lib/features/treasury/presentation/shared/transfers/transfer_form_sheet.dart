import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/enum/status.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/treasury_transfer_model.dart';
import '../logic/treasuries_bloc.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_actions_listener.dart';
import 'transfer_form.dart';

/// BottomSheet تحويل جديد، أو تعديل تحويل موجود ([transfer]).
///
/// بعد النجاح الشيت بتتقفل وبتظهر رسالة النجاح، وكل الليستات والأرصدة
/// بتتحدّث لوحدها عن طريق `TreasuryChangeNotifier`.
abstract final class TransferFormSheet {
  const TransferFormSheet._();

  /// [initialFromTreasuryId]: الخزنة "من" المختارة مسبقاً (من شاشة خزنة).
  ///
  /// بترجع `true` لو الحفظ نجح.
  static Future<bool> show(
    BuildContext context, {
    TreasuryTransfer? transfer,
    int? initialFromTreasuryId,
  }) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<TreasuryActionsBloc>(
            create: (_) => getIt<TreasuryActionsBloc>(),
          ),
          BlocProvider<TreasuriesBloc>(
            create: (_) =>
                getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
          ),
        ],
        child: _TransferFormListener(
          child: TransferForm(
            transfer: transfer,
            initialFromTreasuryId: initialFromTreasuryId,
          ),
        ),
      ),
    );

    if (message != null && context.mounted) {
      AppSnack.success(context, message);
    }
    return message != null;
  }
}

/// النجاح بيقفل الشيت برسالة النجاح. الخطأ بيتعرض جوه الفورم.
class _TransferFormListener extends StatelessWidget {
  const _TransferFormListener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TreasuryActionsBloc, TreasuryActionsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.status == Status.success,
      listener: (context, state) =>
          Navigator.of(context)
              .pop(TreasuryActionsListener.successMessage(state)),
      child: child,
    );
  }
}
