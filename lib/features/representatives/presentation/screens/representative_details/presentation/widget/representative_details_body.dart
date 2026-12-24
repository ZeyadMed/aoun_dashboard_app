import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/pinned_tab_bar.dart';
import '../../../commission_payouts/presentation/logic/commission_payouts_bloc.dart';
import '../../../representative_statement/presentation/logic/representative_statement_bloc.dart';
import '../logic/representative_details_bloc.dart';
import 'representative_contracts_tab.dart';
import 'representative_details_app_bar.dart';
import 'representative_details_header.dart';
import 'representative_payouts_tab.dart';
import 'representative_summary_tab.dart';

/// رقم كل تبويب.
abstract final class RepresentativeDetailsTabs {
  const RepresentativeDetailsTabs._();

  static const int summary = 0;
  static const int contracts = 1;
  static const int payouts = 2;
}

/// `CustomScrollView` واحد فيه الهيدر والتبويبات، والمحتوى تحت بيتغيّر
/// حسب [tab]. الـ scroll واحد للشاشة كلها فتحميل الصفحات من هنا.
class RepresentativeDetailsBody extends StatelessWidget {
  const RepresentativeDetailsBody({
    super.key,
    required this.representativeId,
    required this.tab,
    required this.onTabChanged,
  });

  final int representativeId;
  final int tab;
  final ValueChanged<int> onTabChanged;

  Future<void> _refresh(BuildContext context) async {
    final details = context.read<RepresentativeDetailsBloc>();
    context
        .read<SubTreasuriesBloc>()
        .add(const LoadSubTreasuriesEvent(reset: false));
    context
        .read<RepresentativeStatementBloc>()
        .add(const LoadStatementEvent(reset: false));
    context.read<CommissionPayoutsBloc>().add(const LoadPageEvent(reset: false));

    details.add(LoadRepresentativeDetailsEvent(representativeId, silent: true));
    await details.stream.firstWhere((s) => s.status != Status.loading);
  }

  bool _onScroll(BuildContext context, ScrollNotification n) {
    if (n.metrics.extentAfter > 400) return false;

    if (tab == RepresentativeDetailsTabs.contracts) {
      final bloc = context.read<RepresentativeStatementBloc>();
      if (bloc.hasMore && bloc.state.status != Status.isLoadingMoreFailure) {
        bloc.add(const LoadMoreStatementEvent());
      }
    } else if (tab == RepresentativeDetailsTabs.payouts) {
      final bloc = context.read<CommissionPayoutsBloc>();
      if (bloc.hasMore && bloc.state.status != Status.isLoadingMoreFailure) {
        bloc.add(const LoadMorePageEvent());
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RepresentativeDetailsBloc, RepresentativeDetailsState>(
      builder: (context, state) {
        final rep = state.data;

        if (rep == null) {
          return CustomScrollView(
            slivers: [
              const RepresentativeDetailsAppBar(),
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<RepresentativeDetailsBloc>()
                            .add(LoadRepresentativeDetailsEvent(representativeId)),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          edgeOffset: MediaQuery.of(context).padding.top + kToolbarHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(context, n),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                RepresentativeDetailsAppBar(representative: rep),
                SliverToBoxAdapter(
                  child: RepresentativeDetailsHeader(representative: rep),
                ),
                PinnedTabBar(
                  onChanged: onTabChanged,
                  tabs: [
                    'representatives.tab_summary'.tr(),
                    'representatives.tab_contracts'.tr(),
                    'representatives.tab_payouts'.tr(),
                  ],
                ),
                switch (tab) {
                  RepresentativeDetailsTabs.contracts =>
                    RepresentativeContractsTab(representative: rep),
                  RepresentativeDetailsTabs.payouts =>
                    const RepresentativePayoutsTab(),
                  _ => RepresentativeSummaryTab(representative: rep),
                },
                SliverToBoxAdapter(child: SizedBox(height: 32.h)),
              ],
            ),
          ),
        );
      },
    );
  }
}
