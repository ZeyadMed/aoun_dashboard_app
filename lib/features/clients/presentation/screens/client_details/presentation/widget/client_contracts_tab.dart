import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../shared/reminder/client_reminder_sheet.dart';
import '../logic/client_contracts_bloc.dart';
import 'client_contract_card.dart';
import 'client_remind_all_button.dart';
import 'client_representative_filter.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// تبويب "العقود" — بيرجع sliver لأنه جزء من `CustomScrollView` الشاشة.
///
/// تحميل الصفحات بيتعمل من `NotificationListener` في الشاشة، لأن الـ scroll
/// واحد للشاشة كلها.
class ClientContractsTab extends StatelessWidget {
  const ClientContractsTab({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final horizontal = context.contentHorizontalPadding(16.w);

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 16.h, horizontal, 0),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (permissions.canFilterByRepresentative)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: const ClientRepresentativeFilter(),
              ),
            ),
          SliverToBoxAdapter(child: ClientRemindAllButton(clientId: clientId)),
          BlocBuilder<ClientContractsBloc, ClientContractsState>(
            builder: (context, state) {
              final bloc = context.read<ClientContractsBloc>();
              final contracts = state.data?.items.data ?? const [];

              if (contracts.isEmpty) {
                return SliverToBoxAdapter(
                  child: switch (state.status) {
                    Status.initial || Status.loading => Column(
                        spacing: 12.h,
                        children: List.generate(
                          3,
                          (_) => Container(
                            height: 150.h,
                            decoration: BoxDecoration(
                              color: AppColors.bgTertiary,
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                        ),
                      ),
                    Status.failure => AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () =>
                            bloc.add(LoadClientContractsEvent(clientId)),
                      ),
                    _ => AppEmptyView(
                        title: 'clients.no_contracts_title'.tr(),
                        subtitle: 'clients.no_contracts_sub'.tr(),
                        icon: Icons.description_outlined,
                      ),
                  },
                );
              }

              final loadMoreFailed =
                  state.status == Status.isLoadingMoreFailure;
              final showFooter = (state.data?.items.hasMore ?? false) ||
                  state.status == Status.isLoadingMore ||
                  loadMoreFailed;

              return SliverList.separated(
                itemCount: contracts.length + (showFooter ? 1 : 0),
                separatorBuilder: (_, _) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  if (index >= contracts.length) {
                    return LoadMoreIndicator(
                      failed: loadMoreFailed,
                      onRetry: () =>
                          bloc.add(const LoadMoreClientContractsEvent()),
                    );
                  }

                  final contract = contracts[index];
                  final canCollect =
                      permissions.canManageContracts && contract.isDue;
                  return ClientContractCard(
                    contract: contract,
                    showPurchasePrice: permissions.canViewPurchasePrice,
                    onTap: () => context.push(
                      AppRouter.contractDetailsPath(contract.id),
                    ),
                    onCollect: canCollect
                        ? () => context.push(
                              AppRouter.contractCollectPath(contract.id),
                            )
                        : null,
                    onRemind: contract.isDue
                        ? () => ClientReminderSheet.show(
                              context,
                              clientId: clientId,
                              contractId: contract.id,
                            )
                        : null,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
