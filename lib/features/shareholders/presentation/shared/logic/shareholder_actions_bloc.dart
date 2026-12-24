import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/shareholder_profits_data_source.dart';
import '../../../data/shareholders_data_source.dart';
import '../../../models/shareholder_change.dart';
import 'module_actions_bloc.dart';
import 'shareholder_actions_event.dart';

export 'shareholder_actions_event.dart';

typedef ShareholderActionsState = BaseState<ShareholderAction>;

/// إضافة/تعديل/حذف مساهم، وإيداع/سحب رأس المال وتعديله وحذفه، والرسملة،
/// وإيداع/سحب رصيد الشركة وتعديله وحذفه.
///
/// بعد النجاح بيبلّغ [ShareholderChangeNotifier]، ولو فلوس اتحركت في خزنة
/// بيبلّغ [TreasuryChangeNotifier] كمان عشان شاشات الخزن تتحدّث.
class ShareholderActionsBloc
    extends ModuleActionsBloc<ShareholderActionsEvent, ShareholderAction> {
  final ShareholdersDataSource _shareholders;
  final ShareholderProfitsDataSource _profits;
  final ShareholderChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  ShareholderActionsBloc(
    this._shareholders,
    this._profits,
    this._changes,
    this._treasuryChanges,
  ) {
    onAction<CreateShareholderEvent>(
      action: (e) => e.action,
      request: (e) => _shareholders.createShareholder(e.request),
      // الخزنة بتزيد بالمبلغ.
      onSuccess: (_, _) => _notify(ShareholderChange.shareholder, money: true),
    );
    onAction<UpdateShareholderEvent>(
      action: (e) => e.action,
      request: (e) => _shareholders.updateShareholder(e.id, e.request),
      onSuccess: (_, _) => _notify(ShareholderChange.shareholder),
    );
    onAction<DeleteShareholderEvent>(
      action: (e) => e.action,
      request: (e) => _shareholders.deleteShareholder(e.id),
      onSuccess: (_, _) => _notify(ShareholderChange.shareholder, money: true),
    );
    onAction<SaveCapitalTransactionEvent>(
      action: (e) => e.action,
      request: (e) {
        final txId = e.transactionId;
        return txId == null
            ? _shareholders.addCapitalTransaction(e.shareholderId, e.request)
            : _shareholders.updateCapitalTransaction(
                e.shareholderId,
                txId,
                e.request,
              );
      },
      onSuccess: (_, _) => _notify(ShareholderChange.capital, money: true),
    );
    onAction<DeleteCapitalTransactionEvent>(
      action: (e) => e.action,
      request: (e) => _shareholders.deleteCapitalTransaction(
        e.shareholderId,
        e.transactionId,
      ),
      onSuccess: (_, _) => _notify(ShareholderChange.capital, money: true),
    );
    onAction<CapitalizeProfitEvent>(
      action: (e) => e.action,
      request: (e) =>
          _shareholders.capitalizeProfit(e.shareholderId, e.request),
      onSuccess: (_, _) => _notify(ShareholderChange.capital, money: true),
    );
    onAction<SaveCompanyTransactionEvent>(
      action: (e) => e.action,
      request: (e) {
        final txId = e.transactionId;
        return txId == null
            ? _profits.addCompanyTransaction(e.request)
            : _profits.updateCompanyTransaction(txId, e.source, e.request);
      },
      onSuccess: (_, _) => _notify(ShareholderChange.company, money: true),
    );
    onAction<DeleteCompanyTransactionEvent>(
      action: (e) => e.action,
      request: (e) =>
          _profits.deleteCompanyTransaction(e.transactionId, e.source),
      onSuccess: (_, _) => _notify(ShareholderChange.company, money: true),
    );
  }

  void _notify(ShareholderChange change, {bool money = false}) {
    _changes.notify(change);
    if (money) _treasuryChanges.notify(TreasuryChange.voucher);
  }
}
