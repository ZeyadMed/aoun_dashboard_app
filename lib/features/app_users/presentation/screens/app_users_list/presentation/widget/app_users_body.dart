import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/app_users_bloc.dart';
import 'app_user_card.dart';

/// الليستة بكل حالاتها مع السحب للتحديث.
class AppUsersBody extends StatelessWidget {
  const AppUsersBody({super.key});

  Future<void> _refresh(AppUsersBloc bloc) async {
    bloc.add(const LoadAppUsersEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUsersBloc, AppUsersState>(
      builder: (context, state) {
        final bloc = context.read<AppUsersBloc>();
        final data = state.data ?? const AppUsersData();
        final users = data.visible;
        final horizontal = context.contentHorizontalPadding(16.w);

        if (data.users.isEmpty) {
          switch (state.status) {
            case Status.initial || Status.loading:
              return const AppLoadingListView(height: 90);
            case Status.failure:
              return AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadAppUsersEvent()),
              );
            default:
              break;
          }
        }

        if (users.isEmpty) {
          final filtered = data.search.isNotEmpty || data.role != null;
          return RefreshIndicator(
            onRefresh: () => _refresh(bloc),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: filtered
                      ? AppEmptyView(
                          title: 'representatives.empty_search_title'.tr(),
                          subtitle: 'representatives.empty_search_sub'.tr(),
                          icon: Icons.search_off,
                        )
                      : AppEmptyView(
                          title: 'app_users.empty_title'.tr(),
                          subtitle: 'app_users.empty_sub'.tr(),
                          icon: Icons.manage_accounts_outlined,
                        ),
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontal,
              0,
              horizontal,
              96.h,
            ),
            itemCount: users.length,
            separatorBuilder: (_, _) => SizedBox(height: 10.h),
            itemBuilder: (context, index) => AppUserCard(
              user: users[index],
              roleName: data.roleName(users[index].role),
            ),
          ),
        );
      },
    );
  }
}
