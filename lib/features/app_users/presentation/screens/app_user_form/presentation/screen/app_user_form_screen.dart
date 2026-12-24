import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/app_user_model.dart';
import '../../../../shared/logic/app_roles_bloc.dart';
import '../logic/app_user_form_bloc.dart';
import '../widget/app_user_form_loader.dart';
import '../widget/app_user_form_view.dart';

/// إضافة مستخدم ([userId] = `null`) أو تعديله — `UserManagement`.
///
/// المندوب مش بيتضاف من هنا (بيتعمل من "إضافة مندوب" عشان بياناته
/// التانية)، فدور "مندوب" مش في القايمة.
class AppUserFormScreen extends StatelessWidget {
  const AppUserFormScreen({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    final id = userId;
    final title = id == null ? 'app_users.add_title' : 'app_users.edit_title';

    if (!getIt<PermissionsService>().canManageAppUsers) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    Widget form(AppUser? user) => MultiBlocProvider(
          providers: [
            BlocProvider<AppUserFormBloc>(
              create: (_) => getIt<AppUserFormBloc>(),
            ),
            BlocProvider<AppRolesBloc>(
              create: (_) => getIt<AppRolesBloc>()..add(const LoadAppRolesEvent()),
            ),
          ],
          child: AppUserFormView(userId: id, initial: user),
        );

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: id == null ? form(null) : AppUserFormLoader(userId: id, builder: form),
    );
  }
}
