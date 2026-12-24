import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../logic/client_order_actions_bloc.dart';
import '../logic/client_orders_bloc.dart';
import '../widget/client_orders_body.dart';
import '../widget/client_orders_listener.dart';

/// طلبات تطبيق العملاء: عرض، رفض، وتحويل لعقد.
///
/// الـ endpoint مش بيتفلتر للمندوب، فالشاشة للأدمن بس.
class ClientOrdersScreen extends StatelessWidget {
  const ClientOrdersScreen({super.key});

  /// ترتيب التبويبات.
  static const List<ClientOrderStatus> tabs = [
    ClientOrderStatus.pending,
    ClientOrderStatus.accepted,
    ClientOrderStatus.rejected,
  ];

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewClientOrders) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'client_orders.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ClientOrdersBloc>(
          create: (_) =>
              getIt<ClientOrdersBloc>()..add(const LoadClientOrdersEvent()),
        ),
        BlocProvider<ClientOrderActionsBloc>(
          create: (_) => getIt<ClientOrderActionsBloc>(),
        ),
        // المخازن والخزن والمناديب لشاشة التحويل.
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>(),
        ),
      ],
      child: const _ClientOrdersView(),
    );
  }
}

class _ClientOrdersView extends StatefulWidget {
  const _ClientOrdersView();

  @override
  State<_ClientOrdersView> createState() => _ClientOrdersViewState();
}

class _ClientOrdersViewState extends State<_ClientOrdersView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ClientOrdersBloc>();
    final horizontal = context.contentHorizontalPadding(16.w);

    return ClientOrdersListener(
      child: DefaultTabController(
        length: ClientOrdersScreen.tabs.length,
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'client_orders.title',
            bottom: TabBar(
              labelStyle:
                  AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
              unselectedLabelStyle: AppTextTheme.body2,
              labelColor: AppColors.mainAppColor,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.mainAppColor,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: AppColors.border,
              tabs: [
                for (final status in ClientOrdersScreen.tabs)
                  Tab(text: 'client_orders.tab_${status.name}'.tr()),
              ],
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  horizontal,
                  10.h,
                  horizontal,
                  4.h,
                ),
                child: AppSearchBar(
                  controller: _searchController,
                  hintText: 'client_orders.search_hint'.tr(),
                  onChanged: (value) =>
                      bloc.add(SearchClientOrdersEvent(value)),
                  onClear: () {
                    _searchController.clear();
                    bloc.add(const SearchClientOrdersEvent(''));
                  },
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final status in ClientOrdersScreen.tabs)
                      ClientOrdersBody(status: status),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
