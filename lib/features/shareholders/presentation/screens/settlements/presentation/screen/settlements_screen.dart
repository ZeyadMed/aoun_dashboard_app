import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../logic/settlements_bloc.dart';
import '../widget/settlement_card.dart';

/// سجل تسويات الأرباح — للعرض بس (التسويات مبتتعدلش ولا بتتحذف).
class SettlementsScreen extends StatelessWidget {
  const SettlementsScreen({super.key});

  static const _title = 'shareholders.settlements_title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<SettlementsBloc>(
      create: (_) => getIt<SettlementsBloc>()..add(const LoadPageEvent()),
      child: PagedSearchListener<SettlementsBloc, SettlementSummary>(
        child: Scaffold(
          appBar: const CustomAppBar(title: _title),
          body: Column(
            children: [
              PagedSearchToolbar<SettlementsBloc>(
                hintText: 'shareholders.settlements_search'.tr(),
              ),
              Expanded(
                child: PagedSearchBody<SettlementsBloc, SettlementSummary>(
                  emptyTitle: 'shareholders.no_settlements_title'.tr(),
                  emptySubtitle: 'shareholders.no_settlements_sub'.tr(),
                  emptyIcon: Icons.history_rounded,
                  itemBuilder: (context, s) => SettlementCard(settlement: s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
