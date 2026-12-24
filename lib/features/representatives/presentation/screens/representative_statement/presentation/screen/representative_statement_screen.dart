import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../logic/representative_statement_bloc.dart';
import '../widget/representative_statement_listener.dart';
import '../widget/statement_body.dart';
import '../widget/statement_totals_bar.dart';

/// كشف حساب المندوب.
///
/// - [representativeId] موجود → كشف الأدمن (`UserManagement`)، و0 =
///   "الإدارة"، ويقدر يغيّر المندوب من الـ AppBar.
/// - [representativeId] = `null` → "حسابي" (`me/statement`) للمندوب بس.
class RepresentativeStatementScreen extends StatelessWidget {
  const RepresentativeStatementScreen({super.key, this.representativeId});

  final int? representativeId;

  bool get _isMine => representativeId == null;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final allowed = _isMine
        ? permissions.canViewMyStatement
        : permissions.canManageRepresentatives;

    if (!allowed) {
      return Scaffold(
        appBar: CustomAppBar(
          title: _isMine
              ? 'representatives.my_account'
              : 'representatives.statement_title',
        ),
        body: const NoPermissionView(),
      );
    }

    final id = representativeId;
    return MultiBlocProvider(
      providers: [
        BlocProvider<RepresentativeStatementBloc>(
          create: (_) {
            final bloc = getIt<RepresentativeStatementBloc>();
            return id == null
                ? (bloc..add(const LoadStatementEvent()))
                : (bloc..add(SelectStatementRepresentativeEvent(id)));
          },
        ),
        // اختيار المندوب أو "الإدارة" (الـ lookup بيتخزّن طول الجلسة).
        if (!_isMine)
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>(),
          ),
      ],
      child: RepresentativeStatementListener(
        child: Scaffold(
          body: StatementBody(isMine: _isMine),
          bottomNavigationBar: const StatementTotalsBar(),
        ),
      ),
    );
  }
}
