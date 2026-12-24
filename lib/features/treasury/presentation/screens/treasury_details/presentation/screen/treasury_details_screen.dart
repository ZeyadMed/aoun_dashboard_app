import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../logic/treasury_details_bloc.dart';
import '../widget/treasury_details_body.dart';
import '../widget/treasury_details_listener.dart';
import '../widget/treasury_details_menu.dart';

/// تفاصيل خزنة: هيدر (الاسم والنوع والرصيد) وتبويبين "الحركات"
/// و"التحويلات". التعديل والحذف لـ `Treasury.FullAccess` بس.
class TreasuryDetailsScreen extends StatelessWidget {
  const TreasuryDetailsScreen({
    super.key,
    required this.treasuryId,
    this.initial,
  });

  final int treasuryId;

  /// الخزنة من الليستة — الهيدر بيظهر على طول لحد ما الطلب يرجع.
  final Treasury? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'treasuries.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<TreasuryDetailsBloc>(
          create: (_) =>
              getIt<TreasuryDetailsBloc>()
                ..add(LoadTreasuryDetailsEvent(treasuryId, initial: initial)),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
      ],
      child: _TreasuryDetailsView(treasuryId: treasuryId),
    );
  }
}

class _TreasuryDetailsView extends StatelessWidget {
  const _TreasuryDetailsView({required this.treasuryId});

  final int treasuryId;

  @override
  Widget build(BuildContext context) {
    return TreasuryDetailsListener(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: const CustomAppBar(
            title: 'treasuries.details_title',
            actions: [TreasuryDetailsMenu()],
          ),
          body: TreasuryDetailsBody(treasuryId: treasuryId),
        ),
      ),
    );
  }
}
