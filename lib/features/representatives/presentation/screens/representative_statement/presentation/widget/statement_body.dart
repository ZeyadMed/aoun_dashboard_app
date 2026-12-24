import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/statement_contract_card.dart';
import '../logic/representative_statement_bloc.dart';
import 'statement_app_bar.dart';
import 'statement_search_field.dart';
import 'statement_summary_grid.dart';

/// الـ AppBar (الاسم والرصيد)، و6 مربعات الملخص، والبحث، والعقود.
class StatementBody extends StatelessWidget {
  const StatementBody({super.key, required this.isMine});

  final bool isMine;

  Future<void> _refresh(RepresentativeStatementBloc bloc) async {
    bloc.add(const LoadStatementEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  bool _onScroll(RepresentativeStatementBloc bloc, ScrollNotification n) {
    if (n.metrics.extentAfter < 400 &&
        bloc.hasMore &&
        bloc.state.status != Status.isLoadingMoreFailure) {
      bloc.add(const LoadMoreStatementEvent());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RepresentativeStatementBloc>();
    final horizontal = context.contentHorizontalPadding(16.w);

    return BlocBuilder<RepresentativeStatementBloc,
        RepresentativeStatementState>(
      builder: (context, state) {
        final statement = state.data;

        if (statement == null) {
          return CustomScrollView(
            slivers: [
              StatementAppBar(isMine: isMine),
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => bloc.add(const LoadStatementEvent()),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }

        final contracts = statement.contracts.data;
        final isManagement = statement.representative.id == 0 && !isMine;
        final showFooter = bloc.hasMore ||
            state.status == Status.isLoadingMore ||
            state.status == Status.isLoadingMoreFailure;

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(bloc, n),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                StatementAppBar(isMine: isMine, statement: statement),
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    16.h,
                    horizontal,
                    0,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: StatementSummaryGrid(
                          summary: statement.summary,
                          showCommission: !isManagement,
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      const SliverToBoxAdapter(child: StatementSearchField()),
                      SliverToBoxAdapter(child: SizedBox(height: 12.h)),
                      if (contracts.isEmpty)
                        SliverToBoxAdapter(
                          child: state.status == Status.loading
                              ? Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40.h),
                                  child: const Center(
                                    child: CircularProgressIndicator.adaptive(),
                                  ),
                                )
                              : AppEmptyView(
                                  title: bloc.search.isEmpty
                                      ? 'representatives.no_contracts_title'.tr()
                                      : 'representatives.empty_search_title'
                                          .tr(),
                                  subtitle: bloc.search.isEmpty
                                      ? 'representatives.no_contracts_sub'.tr()
                                      : 'representatives.empty_search_sub'.tr(),
                                  icon: Icons.receipt_long_outlined,
                                ),
                        )
                      else
                        SliverList.separated(
                          itemCount: contracts.length + (showFooter ? 1 : 0),
                          separatorBuilder: (_, _) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            if (index >= contracts.length) {
                              return LoadMoreIndicator(
                                failed:
                                    state.status == Status.isLoadingMoreFailure,
                                onRetry: () =>
                                    bloc.add(const LoadMoreStatementEvent()),
                              );
                            }
                            return StatementContractCard(
                              contract: contracts[index],
                              showCommission: !isManagement,
                            );
                          },
                        ),
                      SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
