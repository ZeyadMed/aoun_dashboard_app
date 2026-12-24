import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../treasury/presentation/screens/voucher_form/presentation/logic/capital_classifications_bloc.dart';
import '../../models/capital_transaction_model.dart';
import '../../models/shareholder_model.dart';
import '../../models/statement_models.dart';
import 'capital_movement_form.dart';
import 'logic/capital_treasuries_bloc.dart';
import 'logic/shareholder_actions_bloc.dart';

/// القيم الحالية لحركة بتتعدّل (حركة رأس مال، أو حركة في كشف الشركة).
class CapitalMovementInitial {
  const CapitalMovementInitial({
    required this.id,
    required this.type,
    required this.amount,
    this.treasuryId,
    this.date,
    this.notes,
    this.classificationId,
    this.classificationName,
    this.source = CompanyEntrySource.voucher,
  });

  factory CapitalMovementInitial.fromTransaction(CapitalTransaction tx) =>
      CapitalMovementInitial(
        id: tx.id,
        type: tx.direction == CapitalDirection.withdrawal
            ? CapitalMovementType.payment
            : CapitalMovementType.receipt,
        amount: tx.amount,
        treasuryId: tx.treasuryId,
        date: tx.date,
        notes: tx.notes,
        classificationId: tx.classificationId,
        classificationName: tx.classificationName,
      );

  factory CapitalMovementInitial.fromCompanyEntry(CompanyStatementEntry e) =>
      CapitalMovementInitial(
        id: e.id,
        type: e.isIncoming
            ? CapitalMovementType.receipt
            : CapitalMovementType.payment,
        amount: e.amount,
        treasuryId: e.counterpartyTreasuryId,
        date: e.date,
        notes: e.notes,
        classificationId: e.classificationId,
        classificationName: e.classificationName,
        source: e.source,
      );

  final int id;
  final CapitalMovementType type;
  final num amount;
  final int? treasuryId;
  final DateTime? date;
  final String? notes;
  final int? classificationId;
  final String? classificationName;

  /// للشركة بس — بيتبعت `?source=` مع التعديل.
  final CompanyEntrySource source;
}

/// BottomSheet إيداع/سحب: على رأس مال مساهم ([showForShareholder]) أو على
/// رصيد الشركة ([showForCompany])، جديد أو تعديل.
///
/// بترجع `true` لو الحفظ نجح. الشاشات المفتوحة بتتحدّث لوحدها عن طريق
/// `ShareholderChangeNotifier`.
abstract final class CapitalMovementSheet {
  const CapitalMovementSheet._();

  static Future<bool> showForShareholder(
    BuildContext context, {
    required Shareholder shareholder,
    CapitalTransaction? transaction,
  }) => _show(
    context,
    shareholder: shareholder,
    initial: transaction == null
        ? null
        : CapitalMovementInitial.fromTransaction(transaction),
  );

  static Future<bool> showForCompany(
    BuildContext context, {
    CompanyStatementEntry? entry,
  }) => _show(
    context,
    initial: entry == null
        ? null
        : CapitalMovementInitial.fromCompanyEntry(entry),
  );

  static Future<bool> _show(
    BuildContext context, {
    Shareholder? shareholder,
    CapitalMovementInitial? initial,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<ShareholderActionsBloc>(
            create: (_) => getIt<ShareholderActionsBloc>(),
          ),
          BlocProvider<CapitalTreasuriesBloc>(
            create: (_) =>
                getIt<CapitalTreasuriesBloc>()
                  ..add(const LoadCapitalTreasuriesEvent()),
          ),
          BlocProvider<CapitalClassificationsBloc>(
            create: (_) =>
                getIt<CapitalClassificationsBloc>()
                  ..add(const LoadCapitalClassificationsEvent()),
          ),
        ],
        child: _CloseOnSuccess(
          child: CapitalMovementForm(
            shareholder: shareholder,
            initial: initial,
          ),
        ),
      ),
    );

    if (saved == true && context.mounted) {
      AppSnack.success(
        context,
        (initial == null
                ? 'shareholders.movement_saved'
                : 'shareholders.movement_updated')
            .tr(),
      );
    }
    return saved == true;
  }
}

/// النجاح بيقفل الشيت. الخطأ بيتعرض جوه الفورم (الـ SnackBar بيبقى ورا
/// الشيت).
class _CloseOnSuccess extends StatelessWidget {
  const _CloseOnSuccess({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShareholderActionsBloc, ShareholderActionsState>(
      listenWhen: (p, c) => p.status != c.status && c.status == Status.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      child: child,
    );
  }
}
