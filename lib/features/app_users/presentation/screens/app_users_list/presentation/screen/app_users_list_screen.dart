import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../auth/presentation/shared/impersonation_scope.dart';
import '../logic/app_user_actions_bloc.dart';
import '../logic/app_users_bloc.dart';
import '../widget/app_users_add_fab.dart';
import '../widget/app_users_body.dart';
import '../widget/app_users_listener.dart';
import '../widget/app_users_toolbar.dart';

/// المستخدمين (حسابات الدخول) — `UserManagement`. القائمة كاملة من غير
/// pagination، فالبحث والفلترة بالدور في التطبيق.
class AppUsersListScreen extends StatelessWidget {
  const AppUsersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageAppUsers) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'app_users.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<AppUsersBloc>(
          create: (_) => getIt<AppUsersBloc>()..add(const LoadAppUsersEvent()),
        ),
        BlocProvider<AppUserActionsBloc>(
          create: (_) => getIt<AppUserActionsBloc>(),
        ),
      ],
      child: const ImpersonationScope(child: _AppUsersListView()),
    );
  }
}

class _AppUsersListView extends StatelessWidget {
  const _AppUsersListView();

  @override
  Widget build(BuildContext context) {
    return const AppUsersListener(
      child: Stack(
        children: [
          Scaffold(
            appBar: CustomAppBar(title: 'app_users.title'),
            floatingActionButton: AppUsersAddFab(),
            body: Column(
              children: [
                AppUsersToolbar(),
                Expanded(child: AppUsersBody()),
              ],
            ),
          ),
          ImpersonationBusyOverlay(),
        ],
      ),
    );
  }
}
