import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../logic/client_contracts_bloc.dart';
import '../logic/client_details_bloc.dart';
import '../logic/client_statement_bloc.dart';
import 'client_collect_button.dart';
import 'client_contracts_tab.dart';
import 'client_details_app_bar.dart';
import 'client_details_header.dart';
import 'client_details_stats.dart';
import 'client_details_tab_bar.dart';
import 'client_info_tab.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// رقم كل تبويب.
abstract final class ClientDetailsTabs {
  const ClientDetailsTabs._();

  static const int info = 0;
  static const int contracts = 1;
}

/// محتوى شاشة التفاصيل: `CustomScrollView` واحد فيه الهيدر والإحصائيات
/// والتبويبات، والمحتوى تحت بيتغيّر حسب [tab].
class ClientDetailsBody extends StatelessWidget {
  const ClientDetailsBody({
    super.key,
    required this.clientId,
    required this.tab,
    required this.onTabChanged,
  });

  final int clientId;
  final int tab;
  final ValueChanged<int> onTabChanged;

  /// بيحدّث كل حاجة، وبيستنى بيانات العميل عشان مؤشر السحب يختفي صح.
  Future<void> _refresh(BuildContext context) async {
    final details = context.read<ClientDetailsBloc>();
    context
        .read<ClientContractsBloc>()
        .add(LoadClientContractsEvent(clientId, reset: false));
    context
        .read<ClientStatementBloc>()
        .add(LoadClientStatementEvent(clientId));

    details.add(LoadClientDetailsEvent(clientId, silent: true));
    await details.stream.firstWhere((s) => s.status != Status.loading);
  }

  /// تحميل صفحات العقود — الـ scroll واحد للشاشة كلها.
  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (tab != ClientDetailsTabs.contracts ||
        notification.metrics.extentAfter > 400) {
      return false;
    }

    final contracts = context.read<ClientContractsBloc>();
    final state = contracts.state;
    if ((state.data?.items.hasMore ?? false) &&
        state.status != Status.isLoadingMoreFailure) {
      contracts.add(const LoadMoreClientContractsEvent());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientDetailsBloc, ClientDetailsState>(
      builder: (context, state) {
        final details = state.data;

        // أول تحميل أو فشل قبل ما أي بيانات توصل.
        if (details == null) {
          return CustomScrollView(
            slivers: [
              const ClientDetailsAppBar(),
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<ClientDetailsBloc>()
                            .add(LoadClientDetailsEvent(clientId)),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          // المؤشر يظهر تحت الـ AppBar الثابت مش وراه.
          edgeOffset: MediaQuery.of(context).padding.top + kToolbarHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(context, n),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                ClientDetailsAppBar(client: details.client),
                SliverToBoxAdapter(
                  child: ClientDetailsHeader(client: details.client),
                ),
                if (getIt<PermissionsService>().canManageContracts &&
                    details.totalContractsCount > 0)
                  SliverToBoxAdapter(
                    child: ClientCollectButton(clientId: clientId),
                  ),
                SliverToBoxAdapter(child: ClientDetailsStats(details: details)),
                ClientDetailsTabBar(onChanged: onTabChanged),
                if (tab == ClientDetailsTabs.info)
                  ClientInfoTab(client: details.client)
                else
                  ClientContractsTab(clientId: clientId),
                // مساحة للـ FAB عشان ميغطيش آخر عنصر.
                SliverToBoxAdapter(child: SizedBox(height: 96.h)),
              ],
            ),
          ),
        );
      },
    );
  }
}
