import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../auth/presentation/shared/impersonation_scope.dart';
import '../../../../shared/logic/commission_payout_actions_bloc.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../commission_payouts/presentation/logic/commission_payouts_bloc.dart';
import '../../../representative_statement/presentation/logic/representative_statement_bloc.dart';
import '../logic/representative_actions_bloc.dart';
import '../logic/representative_details_bloc.dart';
import '../widget/representative_details_body.dart';
import '../widget/representative_details_listener.dart';

/// تفاصيل مندوب: الملخص (الخزن والعمولة)، والعقود (كشف الحساب)، وسندات
/// العمولة. محتاجة `UserManagement`.
class RepresentativeDetailsScreen extends StatelessWidget {
  const RepresentativeDetailsScreen({super.key, required this.representativeId});

  final int representativeId;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageRepresentatives) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'representatives.details_title'),
        body: NoPermissionView(),
      );
    }

    final id = representativeId;
    return MultiBlocProvider(
      providers: [
        BlocProvider<RepresentativeDetailsBloc>(
          create: (_) => getIt<RepresentativeDetailsBloc>()
            ..add(LoadRepresentativeDetailsEvent(id)),
        ),
        BlocProvider<SubTreasuriesBloc>(
          create: (_) =>
              getIt<SubTreasuriesBloc>()..add(const LoadSubTreasuriesEvent()),
        ),
        BlocProvider<RepresentativeStatementBloc>(
          create: (_) => getIt<RepresentativeStatementBloc>()
            ..add(SelectStatementRepresentativeEvent(id)),
        ),
        // بيتقصر على المندوب لما بياناته توصل (الـ listener).
        BlocProvider<CommissionPayoutsBloc>(
          create: (_) => getIt<CommissionPayoutsBloc>(),
        ),
        BlocProvider<CommissionPayoutActionsBloc>(
          create: (_) => getIt<CommissionPayoutActionsBloc>(),
        ),
        BlocProvider<RepresentativeActionsBloc>(
          create: (_) => getIt<RepresentativeActionsBloc>(),
        ),
      ],
      child: ImpersonationScope(child: _RepresentativeDetailsView(id: id)),
    );
  }
}

class _RepresentativeDetailsView extends StatefulWidget {
  const _RepresentativeDetailsView({required this.id});

  final int id;

  @override
  State<_RepresentativeDetailsView> createState() =>
      _RepresentativeDetailsViewState();
}

class _RepresentativeDetailsViewState
    extends State<_RepresentativeDetailsView> {
  int _tab = RepresentativeDetailsTabs.summary;

  @override
  Widget build(BuildContext context) {
    return RepresentativeDetailsListener(
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          body: Stack(
            children: [
              RepresentativeDetailsBody(
                representativeId: widget.id,
                tab: _tab,
                onTabChanged: (index) => setState(() => _tab = index),
              ),
              const Positioned.fill(child: ImpersonationBusyOverlay()),
            ],
          ),
        ),
      ),
    );
  }
}
