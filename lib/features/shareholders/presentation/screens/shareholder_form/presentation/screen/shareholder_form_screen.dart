import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/logic/capital_treasuries_bloc.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../widget/shareholder_form_loader.dart';
import '../widget/shareholder_form_view.dart';

/// إضافة مساهم ([shareholderId] = `null`) أو تعديله. محتاج
/// `Shareholders.FullAccess`.
class ShareholderFormScreen extends StatelessWidget {
  const ShareholderFormScreen({super.key, this.shareholderId, this.initial});

  final int? shareholderId;
  final Shareholder? initial;

  @override
  Widget build(BuildContext context) {
    final isEdit = shareholderId != null;
    final title = isEdit ? 'shareholders.edit_title' : 'shareholders.add_title';

    if (!getIt<PermissionsService>().canEditShareholders) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    Widget form(Shareholder? s) => MultiBlocProvider(
      providers: [
        BlocProvider<ShareholderActionsBloc>(
          create: (_) => getIt<ShareholderActionsBloc>(),
        ),
        BlocProvider<CapitalTreasuriesBloc>(
          create: (_) =>
              getIt<CapitalTreasuriesBloc>()
                ..add(const LoadCapitalTreasuriesEvent()),
        ),
      ],
      child: ShareholderFormView(initial: s),
    );

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: isEdit && initial == null
          ? ShareholderFormLoader(shareholderId: shareholderId!, builder: form)
          : form(initial),
    );
  }
}
