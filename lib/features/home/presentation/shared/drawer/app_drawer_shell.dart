import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import 'app_drawer_menu.dart';

/// الـ drawer بتاع التطبيق بأنيميشن "zoom": الشاشة بتصغر وتتزحلق ناحية
/// النهاية بحواف مدوّرة، والمنيو بيظهر وراها وعناصره داخلة واحد ورا التاني.
/// القفل نفس الأنيميشن بالعكس (كله مربوط بـ controller واحد).
///
/// * الفتح: زرار المنيو ([AppDrawerShell.of]`.toggle()`) أو السحب من حافة
///   البداية.
/// * القفل: الضغط على الشاشة، السحب، أو زرار الرجوع.
///
/// في RTL المنيو على اليمين، فالشاشة بتتزحلق شمال.
class AppDrawerShell extends StatefulWidget {
  const AppDrawerShell({super.key, required this.child});

  final Widget child;

  static AppDrawerShellState of(BuildContext context) {
    final state = context.findAncestorStateOfType<AppDrawerShellState>();
    assert(state != null, 'AppDrawerShell not found in context');
    return state!;
  }

  @override
  State<AppDrawerShell> createState() => AppDrawerShellState();
}

class AppDrawerShellState extends State<AppDrawerShell>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 380);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  /// منحنى ناعم للفتح، وأسرع شوية للقفل.
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  bool get isOpen => _controller.value > 0;

  Future<void> open() => _controller.forward();

  Future<void> close() => _controller.reverse();

  Future<void> toggle() => isOpen ? close() : open();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// عرض المنيو بالـ logical pixels.
  double _menuWidth(BuildContext context) =>
      math.min(MediaQuery.sizeOf(context).width * 0.7, 320);

  // ─── السحب ────────────────────────────────────────────────

  void _onDragUpdate(DragUpdateDetails details, double menuWidth, bool rtl) {
    // في RTL الفتح = السحب ناحية الشمال (delta بالسالب).
    final delta = (details.primaryDelta ?? 0) / menuWidth;
    _controller.value += rtl ? -delta : delta;
  }

  void _onDragEnd(DragEndDetails details, bool rtl) {
    final velocity = details.primaryVelocity ?? 0;
    final opening = rtl ? velocity < 0 : velocity > 0;

    if (velocity.abs() > 400) {
      opening ? open() : close();
    } else {
      _controller.value > 0.5 ? open() : close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final menuWidth = _menuWidth(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => PopScope(
        // الرجوع بيقفل المنيو الأول بدل ما يخرج من الشاشة.
        canPop: !isOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) close();
        },
        child: child!,
      ),
      child: Stack(
        children: [
          // المنيو ورا الشاشة.
          Positioned.fill(
            child: AppDrawerMenu(
              animation: _curve,
              width: menuWidth,
              onClose: close,
            ),
          ),
          _AnimatedContent(
            animation: _curve,
            menuWidth: menuWidth,
            rtl: rtl,
            onClose: close,
            onDragUpdate: (d) => _onDragUpdate(d, menuWidth, rtl),
            onDragEnd: (d) => _onDragEnd(d, rtl),
            child: widget.child,
          ),
          // حافة البداية: السحب منها بيفتح المنيو والشاشة مقفولة.
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => isOpen
                ? const SizedBox.shrink()
                : PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: 20.r,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragUpdate: (d) =>
                          _onDragUpdate(d, menuWidth, rtl),
                      onHorizontalDragEnd: (d) => _onDragEnd(d, rtl),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// الشاشة نفسها: بتصغر وتتزحلق وحوافها بتدوّر، وضل خفيف تحتها.
class _AnimatedContent extends StatelessWidget {
  const _AnimatedContent({
    required this.animation,
    required this.menuWidth,
    required this.rtl,
    required this.onClose,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.child,
  });

  final Animation<double> animation;
  final double menuWidth;
  final bool rtl;
  final VoidCallback onClose;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;
  final Widget child;

  static const double _minScale = 0.82;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        if (t == 0) return child!;

        final scale = 1 - (1 - _minScale) * t;
        // الشاشة بتصغر ناحية حافة النهاية، وبتتزحلق كمان لحد ما المنيو
        // كله يبان (+ هامش صغير).
        final screenWidth = MediaQuery.sizeOf(context).width;
        final shift = menuWidth + 12.r - screenWidth * (1 - _minScale);
        final dx = shift * t * (rtl ? -1 : 1);
        final radius = 28.r * t;

        return Transform(
          alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..translateByDouble(dx, 0, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1),
          child: GestureDetector(
            onTap: onClose,
            onHorizontalDragUpdate: onDragUpdate,
            onHorizontalDragEnd: onDragEnd,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.blackColor.withValues(alpha: 0.25 * t),
                    blurRadius: 30.r,
                    offset: Offset(0, 10.r),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                // الشاشة مش بتستقبل لمس وهي مفتوحة — الضغط بيقفل المنيو.
                child: AbsorbPointer(child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}
