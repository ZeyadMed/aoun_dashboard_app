import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/commission_payout_model.dart';
import '../../../../shared/commission_payout_card.dart';
import '../../../commission_payouts/presentation/logic/commission_payouts_bloc.dart';

/// تبويب سندات العمولة الخاصة بالمندوب.
class RepresentativePayoutsTab extends StatelessWidget {
  const RepresentativePayoutsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final canManage = getIt<PermissionsService>().canPayCommission;

    return BlocBuilder<CommissionPayoutsBloc, PagedState<CommissionPayout>>(
      builder: (context, state) {
        final bloc = context.read<CommissionPayoutsBloc>();
        final payouts = state.data?.data ?? const <CommissionPayout>[];

        final Widget content;
        if (payouts.isEmpty) {
          content = SliverToBoxAdapter(
            child: switch (state.status) {
              Status.initial || Status.loading => Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child:
                      const Center(child: CircularProgressIndicator.adaptive()),
                ),
              Status.failure => AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => bloc.add(const LoadPageEvent()),
                ),
              _ => AppEmptyView(
                  title: 'representatives.no_payouts_title'.tr(),
                  subtitle: 'representatives.no_payouts_sub'.tr(),
                  icon: Icons.receipt_outlined,
                ),
            },
          );
        } else {
          final showFooter = bloc.hasMore ||
              state.status == Status.isLoadingMore ||
              state.status == Status.isLoadingMoreFailure;
          content = SliverList.separated(
            itemCount: payouts.length + (showFooter ? 1 : 0),
            separatorBuilder: (_, _) => SizedBox(height: 10.h),
            itemBuilder: (context, index) {
              if (index >= payouts.length) {
                return LoadMoreIndicator(
                  failed: state.status == Status.isLoadingMoreFailure,
                  onRetry: () => bloc.add(const LoadMorePageEvent()),
                );
              }
              return CommissionPayoutCard(
                payout: payouts[index],
                canManage: canManage,
                showRepresentative: false,
              );
            },
          );
        }

        return SliverPadding(
          padding:
              EdgeInsetsDirectional.fromSTEB(horizontal, 16.h, horizontal, 0),
          sliver: content,
        );
      },
    );
  }
}
