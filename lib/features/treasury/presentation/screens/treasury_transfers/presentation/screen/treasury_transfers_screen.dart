import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/transfers/logic/treasury_transfers_bloc.dart';
import '../../../../shared/transfers/transfer_form_sheet.dart';
import '../../../../shared/transfers/transfers_body.dart';
import '../widget/transfers_filter_button.dart';
import '../widget/treasury_transfers_listener.dart';

/// التحويلات بين الخزن — `Treasury.View`. الفلاتر في BottomSheet، و
/// "تحويل جديد" والتعديل والحذف لـ `Treasury.FullAccess` بس.
class TreasuryTransfersScreen extends StatelessWidget {
  const TreasuryTransfersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'transfers.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<TreasuryTransfersBloc>(
          create: (_) =>
              getIt<TreasuryTransfersBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
        // مصدر خزن الفلاتر.
        BlocProvider<TreasuriesBloc>(
          create: (_) =>
              getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
        ),
      ],
      child: const _TreasuryTransfersView(),
    );
  }
}

class _TreasuryTransfersView extends StatelessWidget {
  const _TreasuryTransfersView();

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageTreasury;

    return TreasuryTransfersListener(
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'transfers.title',
          actions: [TransfersFilterButton()],
        ),
        floatingActionButton: canManage
            ? FloatingActionButton.extended(
                onPressed: () => TransferFormSheet.show(context),
                icon: Icon(Icons.add, size: 20.sp),
                label: Text('transfers.new'.tr()),
              )
            : null,
        body: Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: TransfersBody(
            filterAware: true,
            bottomPadding: canManage ? 96 : 24,
          ),
        ),
      ),
    );
  }
}
