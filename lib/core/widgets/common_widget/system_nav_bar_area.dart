import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';

/// بيحجز شريط لوحده لأزرار نظام Android (رجوع / الرئيسية / التطبيقات) تحت
/// التطبيق كله، عشان مفيش زرار أو شيت يترسم وراها (edge-to-edge).
///
/// متركّب في `MaterialApp.builder` فوق الـ Navigator، فبيغطي الشاشات والشيتات
/// والـ dialogs. الـ padding السفلي بيتشال من اللي جواه عشان `SafeArea`
/// ميحسبوش مرتين. لما الكيبورد يفتح `padding.bottom` بيبقى صفر فالشريط
/// بيختفي و `viewInsets` بيفضل مظبوط.
class SystemNavBarArea extends StatelessWidget {
  const SystemNavBarArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // iOS مفيهوش أزرار، والـ home indicator بيتساب للشاشات زي ما هو.
    if (defaultTargetPlatform != TargetPlatform.android) return child;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = AppColors.bgSecondary;

    return Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: child,
          ),
        ),
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: color,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarContrastEnforced: false,
          ),
          child: ColoredBox(
            color: color,
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ),
      ],
    );
  }
}
