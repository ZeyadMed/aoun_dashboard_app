import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/commission_payout_model.dart';
import '../../../../shared/paged_search_body.dart';
import '../logic/representative_requests_bloc.dart';
import '../widget/representative_request_card.dart';

/// طلبات المناديب (للعرض بس) — `Clients.View`.
class RepresentativeRequestsScreen extends StatelessWidget {
  const RepresentativeRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewRepresentativeRequests) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'representatives.requests_title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<RepresentativeRequestsBloc>(
      create: (_) =>
          getIt<RepresentativeRequestsBloc>()..add(const LoadPageEvent()),
      child: const _RepresentativeRequestsView(),
    );
  }
}

class _RepresentativeRequestsView extends StatelessWidget {
  const _RepresentativeRequestsView();

  @override
  Widget build(BuildContext context) {
    return PagedSearchListener<RepresentativeRequestsBloc,
        RepresentativeRequest>(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'representatives.requests_title'),
        body: Column(
          children: [
            PagedSearchToolbar<RepresentativeRequestsBloc>(
              hintText: 'representatives.requests_search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<RepresentativeRequestsBloc,
                  RepresentativeRequest>(
                emptyTitle: 'representatives.no_requests_title'.tr(),
                emptySubtitle: 'representatives.no_requests_sub'.tr(),
                emptyIcon: Icons.inbox_outlined,
                itemBuilder: (context, request) =>
                    RepresentativeRequestCard(request: request),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
