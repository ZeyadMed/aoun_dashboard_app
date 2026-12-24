import 'package:flutter/material.dart';

import 'app_colors.dart';

/// بيربط [AppColors.isDark] بالثيم الحالي.
///
/// متركّب في `MaterialApp.builder` (main.dart). الشاشات بتستخدم
/// `AppColors.textPrimary` و `AppColors.bgSecondary`... مباشرة، ودول بيتقلبوا
/// حسب الوضع. لما الوضع يتغيّر، بنعيد بناء كل الشاشات المفتوحة عشان تاخد
/// الألوان الجديدة من غير ما تفقد الـ state بتاعها.
class AppColorsScope extends StatelessWidget {
  const AppColorsScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    if (AppColors.isDark != isDark) {
      AppColors.isDark = isDark;
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    }
    return child;
  }
}
