import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/session/session_user_scope.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/drawer/app_drawer_shell.dart';
import '../logic/home_blocs.dart';
import '../widget/home_app_bar.dart';
import '../widget/home_body.dart';
import '../widget/home_listener.dart';
import '../widget/home_my_treasury_card.dart';

/// الشاشة الرئيسية — محتاجة `Dashboard.View`.
///
/// أربع أقسام، كل قسم بـ bloc مستقل بيتحمّل بالتوازي أول ما الشاشة تفتح.
/// فحص التوازن شاشة منفصلة بتتفتح من الـ AppBar (تقيلة على السيرفر).
/// التنقّل لباقي الموديولات من الـ drawer ([AppDrawerShell]).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const SessionUserScope(child: _HomeContent());
}

/// المحتوى حسب صلاحيات المستخدم الحالي.
class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewDashboard) {
      // المندوب من غير `Dashboard.View` بيشوف خزنته وعمولته بس.
      if (permissions.isRepresentative) return const _RepresentativeHome();
      return const Scaffold(
        appBar: CustomAppBar(title: 'home.title'),
        body: NoPermissionView(),
      );
    }

    // `lazy: false`: الأقسام اللي تحت (برّه الشاشة) لازم تبدأ تحميل مع
    // الباقي بالتوازي، مش لما المستخدم يوصلها بالـ scroll.
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeSummaryBloc>(
          lazy: false,
          create: (_) =>
              getIt<HomeSummaryBloc>()..add(const LoadHomeSectionEvent()),
        ),
        BlocProvider<HomeProfitsChartBloc>(
          lazy: false,
          create: (_) =>
              getIt<HomeProfitsChartBloc>()..add(const LoadHomeSectionEvent()),
        ),
        BlocProvider<HomeTopClientsBloc>(
          lazy: false,
          create: (_) =>
              getIt<HomeTopClientsBloc>()..add(const LoadHomeSectionEvent()),
        ),
        BlocProvider<HomeDueInstallmentsBloc>(
          lazy: false,
          create: (_) => getIt<HomeDueInstallmentsBloc>()
            ..add(const LoadHomeSectionEvent()),
        ),
        if (permissions.isRepresentative)
          BlocProvider<SubTreasuriesBloc>(
            create: (_) =>
                getIt<SubTreasuriesBloc>()..add(const LoadSubTreasuriesEvent()),
          ),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return const AppDrawerShell(
      child: HomeListener(
        child: Scaffold(appBar: HomeAppBar(), body: HomeBody()),
      ),
    );
  }
}

/// رئيسية المندوب اللي معندوش `Dashboard.View`: "خزنتي وعمولتي" بس.
class _RepresentativeHome extends StatelessWidget {
  const _RepresentativeHome();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubTreasuriesBloc>(
      create: (_) =>
          getIt<SubTreasuriesBloc>()..add(const LoadSubTreasuriesEvent()),
      child: AppDrawerShell(
        child: Scaffold(
          appBar: const HomeAppBar(),
          body: Builder(
            builder: (context) => RefreshIndicator(
              onRefresh: () async {
                final bloc = context.read<SubTreasuriesBloc>();
                final done = bloc.stream.firstWhere((s) => s.status != Status.loading);
                bloc.add(const LoadSubTreasuriesEvent(reset: false));
                await done;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: context.contentHorizontalPadding(16.w),
                  vertical: 12.h,
                ),
                children: const [HomeMyTreasuryCard()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
