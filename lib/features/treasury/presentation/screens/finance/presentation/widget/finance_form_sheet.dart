import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../models/finance_entry_model.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/treasury_actions_listener.dart';
import 'finance_form.dart';

/// BottomSheet إضافة مصروف/إيراد، أو تعديل [entry].
///
/// محتاجة `TreasuriesBloc` و`ContractLookupsBloc` فوق في الشجرة (الشاشة).
/// بعد النجاح الشيت بتتقفل ورسالة السيرفر بتظهر، والليستة والخزن بيتحدّثوا
/// لوحدهم عن طريق `TreasuryChangeNotifier`. الخطأ بيتعرض جوه الفورم.
abstract final class FinanceFormSheet {
  const FinanceFormSheet._();

  /// بترجع `true` لو الحفظ نجح.
  static Future<bool> show(
    BuildContext context, {
    required FinanceKind kind,
    FinanceEntry? entry,
  }) async {
    final treasuries = context.read<TreasuriesBloc>();
    final lookups = context.read<ContractLookupsBloc>();

    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<TreasuryActionsBloc>(
            create: (_) => getIt<TreasuryActionsBloc>(),
          ),
          BlocProvider<TreasuriesBloc>.value(value: treasuries),
          BlocProvider<ContractLookupsBloc>.value(value: lookups),
        ],
        child: _FinanceFormListener(
          child: FinanceForm(kind: kind, entry: entry),
        ),
      ),
    );

    if (message != null && context.mounted) {
      AppSnack.success(context, message);
    }
    return message != null;
  }
}

/// النجاح بيقفل الشيت برسالة النجاح.
class _FinanceFormListener extends StatelessWidget {
  const _FinanceFormListener({required this.child});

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
