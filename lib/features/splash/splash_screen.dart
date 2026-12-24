import 'dart:math' as math;
import 'package:aoun_dashboard_app/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_dashboard_app/core/enum/status.dart';
import 'package:aoun_dashboard_app/core/service_locator/init/init.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_dashboard_app/core/router/app_router.dart';
import 'package:aoun_dashboard_app/core/extensions/extensions.dart';
import 'package:aoun_dashboard_app/core/theme/app_colors.dart';

import 'logic/splash_bloc.dart';

/// الـ splash: أنيميشن اللوجو، وفي نفس الوقت [SplashBloc] بيتأكد من الجلسة
/// ويحدّث الصلاحيات، والـ listener بيودّي للرئيسية أو الدخول.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SplashBloc>(
      create: (_) => getIt<SplashBloc>()..add(const SplashStartedEvent()),
      child: BlocListener<SplashBloc, BaseState<SplashDestination>>(
        listenWhen: (previous, current) =>
            current.status == Status.success && current.data != null,
        listener: (context, state) => context.go(
          state.data == SplashDestination.home
              ? AppRouter.home
              : AppRouter.login,
        ),
        child: const _SplashView(),
      ),
    );
  }
}

class _SplashView extends StatefulWidget {
  const _SplashView();

  @override
  State<_SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<_SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final AnimationController _loopCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _loaderFade;

  @override
  void initState() {
    super.initState();

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    /// نبض نقط التحميل.
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // اللوجو بيبدأ بنفس حجم الـ splash الأصلية تقريباً وبيكبر شوية.
    _logoScale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _loaderFade = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
    );

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _loopCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // أبيض زي الـ splash الأصلية (flutter_native_splash في pubspec)، عشان
    // الانتقال منها يبقى من غير وميض.
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Image.asset(
                      'assets/svg/logo_app.png',
                      width: context.isTablet ? 420.w : 300.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            FadeTransition(
              opacity: _loaderFade,
              child: _LoadingDots(controller: _loopCtrl),
            ),
            SizedBox(height: 60.h),
          ],
        ),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  const _LoadingDots({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (controller.value + (i * 0.2)) % 1.0;

            final scale = 0.6 + (math.sin(phase * math.pi) * 0.6);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 9.w,
                  height: 9.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandGreen.withValues(
                      alpha: 0.4 + (scale - 0.6) * 0.5,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
