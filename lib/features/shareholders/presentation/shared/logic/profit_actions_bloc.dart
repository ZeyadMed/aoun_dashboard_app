import 'package:equatable/equatable.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/shareholder_profits_data_source.dart';
import '../../../models/profit_settlement_model.dart';
import '../../../models/shareholder_change.dart';
import 'module_actions_bloc.dart';

/// تسوية الأرباح أو رسملة الكل. `metadata['result']` = [ProfitSettlement].
class RunProfitEvent extends Equatable {
  final ProfitRunKind kind;
  final ProfitRunRequest request;

  const RunProfitEvent(this.kind, this.request);

  @override
  List<Object?> get props => [kind, request];
}

typedef ProfitActionsState = BaseState<ProfitRunKind>;

/// تنفيذ تسوية الأرباح أو "إضافة الكل لرأس المال" — قيود دفترية بس.
class ProfitActionsBloc
    extends ModuleActionsBloc<RunProfitEvent, ProfitRunKind> {
  final ShareholderProfitsDataSource _dataSource;

  ProfitActionsBloc(
    this._dataSource,
    ShareholderChangeNotifier changes,
    TreasuryChangeNotifier treasuryChanges,
  ) {
    onAction<RunProfitEvent>(
      action: (e) => e.kind,
      request: (e) => switch (e.kind) {
        ProfitRunKind.settlement => _dataSource.runSettlement(e.request),
        ProfitRunKind.capitalization => _dataSource.capitalizeAll(e.request),
      },
      onSuccess: (_, _) {
        changes.notify(ShareholderChange.profit);
        // أرصدة خزنة الأرباح بتتغيّر.
        treasuryChanges.notify(TreasuryChange.voucher);
      },
    );
  }

  ProfitSettlement? get settlement {
    final value = result;
    return value is ProfitSettlement ? value : null;
  }
}
