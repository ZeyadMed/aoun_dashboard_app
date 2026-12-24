import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/shareholder_model.dart';
import '../logic/shareholders_list_bloc.dart';
import '../logic/shareholders_summary_bloc.dart';
import '../widget/company_shareholder_card.dart';
import '../widget/shareholder_card.dart';
import '../widget/shareholders_add_fab.dart';
import '../widget/shareholders_app_bar_actions.dart';
import '../widget/shareholders_summary_cards.dart';

/// قائمة المساهمين وفوقها الملخص — `Shareholders.View` (Admin و
/// GeneralManager بس).
class ShareholdersListScreen extends StatelessWidget {
  const ShareholdersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'shareholders.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ShareholdersListBloc>(
          create: (_) =>
              getIt<ShareholdersListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<ShareholdersSummaryBloc>(
          create: (_) =>
              getIt<ShareholdersSummaryBloc>()
                ..add(const LoadShareholdersSummaryEvent()),
        ),
      ],
      child: const _ShareholdersListView(),
    );
  }
}

class _ShareholdersListView extends StatelessWidget {
  const _ShareholdersListView();

  @override
  Widget build(BuildContext context) {
    return PagedSearchListener<ShareholdersListBloc, Shareholder>(
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'shareholders.title',
          actions: [ShareholdersAppBarActions()],
        ),
        floatingActionButton: const ShareholdersAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<ShareholdersListBloc>(
              hintText: 'shareholders.search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<ShareholdersListBloc, Shareholder>(
                header: const ShareholdersSummaryCards(),
                bottomPadding: 96,
                emptyTitle: 'shareholders.empty_title'.tr(),
                emptySubtitle: 'shareholders.empty_sub'.tr(),
                emptyIcon: Icons.groups_outlined,
                itemBuilder: (context, shareholder) => shareholder.isCompany
                    ? CompanyShareholderCard(company: shareholder)
                    : ShareholderCard(shareholder: shareholder),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
