import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../treasury/presentation/screens/voucher_form/presentation/logic/capital_classifications_bloc.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../logic/capital_transactions_bloc.dart';
import '../logic/shareholder_details_bloc.dart';
import '../logic/shareholder_statement_bloc.dart';
import '../widget/shareholder_details_actions.dart';
import '../widget/shareholder_details_body.dart';
import '../widget/shareholder_details_listener.dart';
import '../widget/shareholder_details_menu.dart';
import '../widget/statement_share_action.dart';

/// تفاصيل مساهم: الـ Header، وتبويبين (حركات رأس المال / كشف الحساب)،
/// وأزرار الإيداع/السحب والرسملة تحت.
///
/// [initial] من كارت القائمة بيخلي الـ Header يظهر على طول.
class ShareholderDetailsScreen extends StatelessWidget {
  const ShareholderDetailsScreen({
    super.key,
    required this.shareholderId,
    this.initial,
  });

  final int shareholderId;
  final Shareholder? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'shareholders.details_title'),
        body: NoPermissionView(),
      );
    }

    final id = shareholderId;
    return MultiBlocProvider(
      providers: [
        BlocProvider<ShareholderDetailsBloc>(
          create: (_) =>
              getIt<ShareholderDetailsBloc>(param1: id, param2: initial)
                ..add(const LoadShareholderDetailsEvent(silent: true)),
        ),
        BlocProvider<CapitalTransactionsBloc>(
          create: (_) =>
              getIt<CapitalTransactionsBloc>(param1: id)
                ..add(const LoadPageEvent()),
        ),
        BlocProvider<ShareholderStatementBloc>(
          create: (_) =>
              getIt<ShareholderStatementBloc>(param1: id)
                ..add(const LoadReportEvent()),
        ),
        BlocProvider<CapitalClassificationsBloc>(
          create: (_) =>
              getIt<CapitalClassificationsBloc>()
                ..add(const LoadCapitalClassificationsEvent()),
        ),
        BlocProvider<ShareholderActionsBloc>(
          create: (_) => getIt<ShareholderActionsBloc>(),
        ),
      ],
      child: const _ShareholderDetailsView(),
    );
  }
}

class _ShareholderDetailsView extends StatefulWidget {
  const _ShareholderDetailsView();

  @override
  State<_ShareholderDetailsView> createState() =>
      _ShareholderDetailsViewState();
}

class _ShareholderDetailsViewState extends State<_ShareholderDetailsView> {
  int _tab = ShareholderDetailsTabs.capital;

  @override
  Widget build(BuildContext context) {
    return ShareholderDetailsListener(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: const CustomAppBar(
            title: 'shareholders.details_title',
            actions: [StatementShareAction(), ShareholderDetailsMenu()],
          ),
          body: ShareholderDetailsBody(
            tab: _tab,
            onTabChanged: (index) => setState(() => _tab = index),
          ),
          bottomNavigationBar: const ShareholderDetailsActions(),
        ),
      ),
    );
  }
}
