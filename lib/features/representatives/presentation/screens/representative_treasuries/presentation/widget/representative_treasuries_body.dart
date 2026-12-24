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
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/commission_payout_sheet.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/representative_treasury_card.dart';

/// ليستة كروت الخزن بكل حالاتها مع السحب للتحديث.
class RepresentativeTreasuriesBody extends StatelessWidget {
  const RepresentativeTreasuriesBody({super.key});

  Future<void> _refresh(SubTreasuriesBloc bloc) async {
    bloc.add(const LoadSubTreasuriesEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final horizontal = context.contentHorizontalPadding(16.w);

    return BlocConsumer<SubTreasuriesBloc, SubTreasuriesState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.isNotEmpty ?? false),
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      builder: (context, state) {
        final bloc = context.read<SubTreasuriesBloc>();
        final items = state.data ?? const <RepresentativeTreasury>[];

        if (items.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading =>
              AppLoadingListView(height: 200.h),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadSubTreasuriesEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: AppEmptyView(
                        title: 'representatives.no_treasuries_title'.tr(),
                        subtitle: 'representatives.no_treasuries_sub'.tr(),
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                  ),
                ),
              ),
          };
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontal,
              12.h,
              horizontal,
              24.h,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final t = items[index];
              return RepresentativeTreasuryCard(
                treasury: t,
                title: t.representativeName,
                onPay: permissions.canPayCommission
                    ? () => CommissionPayoutSheet.show(
                          context,
                          representativeId: t.representativeId,
                          representativeName: t.representativeName,
                          outstanding: t.outstandingCommission,
                        )
                    : null,
                onTap: permissions.canManageRepresentatives
                    ? () => context.push(
                          AppRouter.representativeDetailsPath(
                            t.representativeId,
                          ),
                        )
                    : null,
              );
            },
          ),
        );
      },
    );
  }
}
