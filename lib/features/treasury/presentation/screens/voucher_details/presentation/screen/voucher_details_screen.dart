import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/vouchers/logic/voucher_details_bloc.dart';
import '../widget/voucher_details_body.dart';
import '../widget/voucher_details_listener.dart';
import '../widget/voucher_share_action.dart';

/// إيصال السند (`GET vouchers/{id}`) — `Treasury.View`. التعديل والحذف حسب
/// `canEdit`/`canDelete` ودور المستخدم.
class VoucherDetailsScreen extends StatelessWidget {
  const VoucherDetailsScreen({
    super.key,
    required this.voucherId,
    this.initial,
  });

  final int voucherId;

  /// السند من الليستة — بيظهر على طول لحد ما التفاصيل توصل.
  final Voucher? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'vouchers.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<VoucherDetailsBloc>(
          create: (_) =>
              getIt<VoucherDetailsBloc>()
                ..add(LoadVoucherDetailsEvent(voucherId, initial: initial)),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
      ],
      child: VoucherDetailsListener(
        child: Scaffold(
          appBar: const CustomAppBar(
            title: 'vouchers.details_title',
            actions: [VoucherShareAction()],
          ),
          body: VoucherDetailsBody(voucherId: voucherId),
        ),
      ),
    );
  }
}
