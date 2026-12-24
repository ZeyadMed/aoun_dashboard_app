import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/enum/status.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/treasury_operation_model.dart';
import '../logic/treasuries_bloc.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_actions_listener.dart';
import 'operation_edit_form.dart';

/// BottomSheet تعديل حركة خزنة.
///
/// بعد النجاح الشيت بتتقفل وبتظهر رسالة السيرفر، وكل الليستات بتتحدّث
/// لوحدها عن طريق `TreasuryChangeNotifier`.
abstract final class OperationEditSheet {
  const OperationEditSheet._();

  /// بترجع `true` لو الحفظ نجح.
  static Future<bool> show(
    BuildContext context,
    TreasuryOperation operation,
  ) async {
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
        child: _OperationEditListener(
          child: OperationEditForm(operation: operation),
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
class _OperationEditListener extends StatelessWidget {
  const _OperationEditListener({required this.child});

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
