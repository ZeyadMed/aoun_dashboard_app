import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contracts_list_model_request.dart';
import '../logic/contracts_list_bloc.dart';
import 'contract_card.dart';

/// محتوى الليستة بكل حالاته: تحميل، خطأ، فاضي، وبيانات.
class ContractsListBody extends StatelessWidget {
  const ContractsListBody({super.key});

  /// بيستنى لحد ما التحديث يخلص عشان مؤشر السحب يختفي في الوقت الصح.
  Future<void> _refresh(ContractsListBloc bloc) async {
    bloc.add(const LoadContractsEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractsListBloc, ContractsListState>(
      builder: (context, state) {
        final bloc = context.read<ContractsListBloc>();
        final contracts = state.data?.data ?? const <ContractListItem>[];

        if (contracts.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading => const AppLoadingListView(),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadContractsEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: _ScrollableEmpty(
                  params: bloc.params,
                  onClearFilters: () => bloc.add(
                    const ApplyContractsFilterEvent(ContractsFilter()),
                  ),
                ),
              ),
          };
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: _ContractsList(contracts: contracts, state: state),
        );
      },
    );
  }
}

class _ContractsList extends StatelessWidget {
  const _ContractsList({required this.contracts, required this.state});

  final List<ContractListItem> contracts;
  final ContractsListState state;

  bool get _hasMore => state.data?.hasMore ?? false;

  /// بيطلب الصفحة اللي بعدها لما المستخدم يقرّب من الآخر. مش بيعيد
  /// المحاولة لوحده بعد الفشل — المستخدم بيدوس "إعادة المحاولة".
  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter < 400 &&
        _hasMore &&
        state.status != Status.isLoadingMoreFailure) {
      context.read<ContractsListBloc>().add(const LoadMoreContractsEvent());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final showFooter = _hasMore ||
        state.status == Status.isLoadingMore ||
        state.status == Status.isLoadingMoreFailure;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(context, n),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: context.contentHorizontalPadding(16.w),
          end: context.contentHorizontalPadding(16.w),
          top: 4.h,
          // مساحة للـ FAB عشان ميغطيش آخر كارت.
          bottom: 96.h,
        ),
        itemCount: contracts.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          if (index >= contracts.length) {
            return LoadMoreIndicator(
              failed: state.status == Status.isLoadingMoreFailure,
              onRetry: () => context
                  .read<ContractsListBloc>()
                  .add(const LoadMoreContractsEvent()),
            );
          }

          final contract = contracts[index];
          return ContractCard(
            contract: contract,
            onTap: () =>
                context.push(AppRouter.contractDetailsPath(contract.id)),
          );
        },
      ),
    );
  }
}

/// الحالة الفاضية جوه scroll، عشان السحب للتحديث يشتغل عليها.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({required this.params, required this.onClearFilters});

  final ContractsListParams params;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final hasFilters = !params.filter.isEmpty;
    final (title, subtitle, icon) = switch (params) {
      ContractsListParams(search: final s) when s.isNotEmpty => (
          'contracts.empty_search_title'.tr(),
          'contracts.empty_search_sub'.tr(),
          Icons.search_off,
        ),
      _ when hasFilters => (
          'contracts.empty_filter_title'.tr(),
          'contracts.empty_filter_sub'.tr(),
          Icons.filter_alt_off_outlined,
        ),
      _ => (
          'contracts.empty_title'.tr(),
          'contracts.empty_sub'.tr(),
          Icons.receipt_long_outlined,
        ),
    };

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            title: title,
            subtitle: subtitle,
            icon: icon,
            action: hasFilters
                ? OutlinedButton(
                    onPressed: onClearFilters,
                    child: Text('contracts.clear_filters'.tr()),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
