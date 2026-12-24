import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/models/representative_model.dart';
import '../../../../../../representatives/presentation/shared/logic/sub_treasuries_bloc.dart';
import '../../../../../../representatives/presentation/shared/representative_treasury_card.dart';

/// "خزنتي وعمولتي" للمندوب: رصيده وعمولته من `sub-treasuries` (السيرفر
/// بيرجّع خزنته هو بس). من غير زرار صرف، والضغط بيفتح "حسابي".
///
/// محتاج [SubTreasuriesBloc] فوق في الشجرة.
class HomeMyTreasuryCard extends StatelessWidget {
  const HomeMyTreasuryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubTreasuriesBloc, SubTreasuriesState>(
      builder: (context, state) {
        final list = state.data ?? const <RepresentativeTreasury>[];
        final Widget child;

        if (list.isNotEmpty) {
          child = RepresentativeTreasuryCard(
            treasury: list.first,
            title: 'representatives.treasury_and_commission'.tr(),
            onTap: () => context.push(AppRouter.myAccount),
          );
        } else if (state.status == Status.failure) {
          child = AppErrorView(
            message: state.errorMessage ?? 'common.error'.tr(),
            onRetry: () => context
                .read<SubTreasuriesBloc>()
                .add(const LoadSubTreasuriesEvent()),
          );
        } else if (state.status == Status.success) {
          child = AppEmptyView(
            title: 'representatives.no_treasury_title'.tr(),
            subtitle: 'representatives.no_treasury_sub'.tr(),
            icon: Icons.account_balance_wallet_outlined,
          );
        } else {
          child = SizedBox(
            height: 160.h,
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: child,
        );
      },
    );
  }
}
