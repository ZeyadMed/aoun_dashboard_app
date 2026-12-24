import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../widget/representative_treasuries_body.dart';

/// خزن المناديب وعمولاتهم — `Treasury.View` أو `Treasury.FullAccess`.
/// زرار صرف العمولة بيظهر لـ `Treasury.FullAccess` بس.
class RepresentativeTreasuriesScreen extends StatelessWidget {
  const RepresentativeTreasuriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allowed =
        getIt<PermissionsService>().canViewRepresentativeTreasuries;
    return Scaffold(
      appBar: const CustomAppBar(title: 'representatives.treasuries_title'),
      body: !allowed
          ? const NoPermissionView()
          : BlocProvider<SubTreasuriesBloc>(
              create: (_) => getIt<SubTreasuriesBloc>()
                ..add(const LoadSubTreasuriesEvent()),
              child: const RepresentativeTreasuriesBody(),
            ),
    );
  }
}
