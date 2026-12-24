import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/balance_check_model_request.dart';
import '../logic/balance_check_bloc.dart';
import 'balance_assets_tab.dart';
import 'balance_obligations_tab.dart';
import 'balance_status_card.dart';

/// كارت الحالة فوق، وتحته تبويبين (الأصول / الالتزامات) — عمودين جنب بعض
/// مش هيكفوا على الموبايل.
class BalanceCheckBody extends StatelessWidget {
  const BalanceCheckBody({super.key});

  Future<void> _refresh(BalanceCheckBloc bloc) async {
    bloc.add(const LoadBalanceCheckEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BalanceCheckBloc, BaseState<BalanceCheck>>(
      builder: (context, state) {
        final bloc = context.read<BalanceCheckBloc>();
        final data = state.data;

        if (data == null) {
          if (state.failure is ForbiddenFailure) {
            return const NoPermissionView();
          }
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => bloc.add(const LoadBalanceCheckEvent()),
            );
          }
          return const AppLoadingListView(itemCount: 5, height: 70);
        }

        final horizontal = context.contentHorizontalPadding(16.w);
        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  horizontal,
                  8.h,
                  horizontal,
                  4.h,
                ),
                child: BalanceStatusCard(data: data),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: TabBar(
                  labelStyle:
                      AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
                  unselectedLabelStyle: AppTextTheme.body2,
                  labelColor: AppColors.mainAppColor,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.mainAppColor,
                  dividerColor: AppColors.border,
                  tabs: [
                    Tab(text: 'home.balance.tab_assets'.tr()),
                    Tab(text: 'home.balance.tab_obligations'.tr()),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: TabBarView(
                    children: [
                      BalanceAssetsTab(
                        assets: data.assets,
                        onRefresh: () => _refresh(bloc),
                      ),
                      BalanceObligationsTab(
                        obligations: data.obligations,
                        onRefresh: () => _refresh(bloc),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
