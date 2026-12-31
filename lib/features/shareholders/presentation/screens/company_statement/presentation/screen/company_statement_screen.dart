import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/capital_movement_sheet.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../logic/company_statement_bloc.dart';
import '../widget/company_statement_body.dart';
import '../widget/company_statement_listener.dart';
import '../widget/company_statement_share_action.dart';

/// كشف حساب الشركة: رصيدها، والحركات (إيداعات / سحب / أرباح)، ومشاركة PDF، وزرار "إيداع / سحب".
class CompanyStatementScreen extends StatelessWidget {
  const CompanyStatementScreen({super.key});

  static const _title = 'shareholders.company_statement_title';

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<CompanyStatementBloc>(
          create: (_) =>
              getIt<CompanyStatementBloc>()..add(const LoadReportEvent()),
        ),
        BlocProvider<ShareholderActionsBloc>(
          create: (_) => getIt<ShareholderActionsBloc>(),
        ),
      ],
      child: CompanyStatementListener(
        child: Scaffold(
          appBar: const CustomAppBar(
            title: _title,
            actions: [CompanyStatementShareAction()],
          ),
          body: const CompanyStatementBody(),
          floatingActionButton: permissions.canEditShareholders
              ? Builder(
                  builder: (context) => FloatingActionButton.extended(
                    onPressed: () =>
                        CapitalMovementSheet.showForCompany(context),
                    icon: Icon(Icons.swap_vert_rounded, size: 20.sp),
                    label: Text(
                      'shareholders.deposit_withdraw'.tr(),
                      style: AppTextTheme.buttonSmall,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
