import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import '../../../../shared/logic/sub_account_actions_bloc.dart';
import '../../../../shared/sub_account_transfer_sheet.dart';
import '../logic/sub_account_transfers_bloc.dart';
import '../widget/sub_account_transfers_body.dart';
import '../widget/sub_account_transfers_filters.dart';
import '../widget/sub_account_transfers_listener.dart';

/// التحويلات بين الحسابات الفرعية — `SubAccounts.View`. الفلاتر: الفترة،
/// ومن حساب، وإلى حساب. "+ تحويل" والتعديل والحذف لـ
/// `SubAccounts.FullAccess`.
class SubAccountTransfersScreen extends StatelessWidget {
  const SubAccountTransfersScreen({super.key, this.initialFilter});

  /// فلتر مبدئي (من سند تحويل في كشف حساب).
  final SubAccountTransfersFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewSubAccounts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'sub_accounts.transfers_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SubAccountTransfersBloc>(
          create: (_) =>
              getIt<SubAccountTransfersBloc>(param1: initialFilter)
                ..add(const LoadPageEvent()),
        ),
        BlocProvider<SubAccountActionsBloc>(
          create: (_) => getIt<SubAccountActionsBloc>(),
        ),
      ],
      child: const _SubAccountTransfersView(),
    );
  }
}

class _SubAccountTransfersView extends StatelessWidget {
  const _SubAccountTransfersView();

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageSubAccounts;

    return SubAccountTransfersListener(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'sub_accounts.transfers_title'),
        floatingActionButton: canManage
            ? FloatingActionButton.extended(
                heroTag: 'sub-account-transfer-add',
                backgroundColor: AppColors.mainAppColor,
                onPressed: () => SubAccountTransferSheet.show(context),
                icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
                label: Text(
                  'sub_accounts.transfer_new'.tr(),
                  style: AppTextTheme.buttonSmall,
                ),
              )
            : null,
        body: Column(
          children: [
            const SubAccountTransfersFilters(),
            Expanded(child: SubAccountTransfersBody(canManage: canManage)),
          ],
        ),
      ),
    );
  }
}
