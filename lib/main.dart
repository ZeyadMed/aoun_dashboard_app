import 'dart:ui' as ui;

import 'package:aoun_dashboard_app/core/bloc/theme_bloc/theme_bloc.dart';
import 'package:aoun_dashboard_app/core/internet_connection/internet_connection_cubit.dart';
import 'package:aoun_dashboard_app/core/internet_connection/internet_connection_state.dart';
import 'package:aoun_dashboard_app/core/internet_connection/offline_screen.dart';
import 'package:aoun_dashboard_app/core/local_storage/local_storage.dart';
import 'package:aoun_dashboard_app/core/router/app_router.dart';
import 'package:aoun_dashboard_app/core/service_locator/init/init.dart';
import 'package:aoun_dashboard_app/core/theme/app_colors_scope.dart';
import 'package:aoun_dashboard_app/core/theme/app_theme.dart';
import 'package:aoun_dashboard_app/core/widgets/common_widget/impersonation_banner.dart';
import 'package:aoun_dashboard_app/core/widgets/common_widget/system_nav_bar_area.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
final appRouter = AppRouter.router;
Future<void> setupServiceLocator() async {
  await HiveServiceImpl.init();
  await DI.execute();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await setupServiceLocator();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: const AounApp(),
    ),
  );
}

class AounApp extends StatelessWidget {
  const AounApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => getIt<ThemeBloc>()),
        BlocProvider<InternetCubit>(create: (_) => InternetCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return BlocBuilder<InternetCubit, InternetState>(
                builder: (context, internetState) {
                  final bool offline = internetState is InternetOffState;

                  return MaterialApp.router(
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.light,
                    darkTheme: AppTheme.dark,
                    themeMode: themeState.themeMode,
                    // الألوان بتتقلب مرة واحدة (AppColorsScope)، فمن غير انيميشن.
                    themeAnimationDuration: Duration.zero,
                    scaffoldMessengerKey: scaffoldMessengerKey,
                    routerConfig: appRouter,
                    localizationsDelegates: context.localizationDelegates,
                    supportedLocales: context.supportedLocales,
                    locale: context.locale,
                    builder: (context, child) {
                      final media = MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.noScaling);
                      return AppColorsScope(
                        child: MediaQuery(
                          data: media,
                          child: Directionality(
                            textDirection: ui.TextDirection.rtl,
                            child: SystemNavBarArea(
                              child: offline
                                  ? const OfflineScreen()
                                  : ImpersonationBanner(
                                      child: child ?? const SizedBox.shrink(),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
