import 'package:easy_localization/easy_localization.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../widgets.dart';
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar(
      {super.key,
      this.title,
      this.bottom,
      this.actions,
      this.leading,
      this.backgroundColor,
      this.foregroundColor,
      this.titleStyle});
  final String? title;
  final Color? backgroundColor;

  /// لون زرار الرجوع والأيقونات. الثيم العام بيخليهم أبيض (للـ AppBar
  /// الملوّن)، والـ AppBar ده خلفيته بلون الكارت، فالافتراضي [AppColors.mainAppColor].
  final Color? foregroundColor;
  final TextStyle? titleStyle;
  final PreferredSizeWidget? bottom;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: LocalizedLabel(
        text: title ?? "Not Found".tr(),
        style: titleStyle ?? TextStyles.darkBold20,
      ),
      backgroundColor: backgroundColor ?? AppColors.bgSecondary,
      foregroundColor: foregroundColor ?? AppColors.mainAppColor,
      forceMaterialTransparency: true,
      elevation: 0,
      centerTitle: true,
      bottom: bottom,
      actions: actions,
      leading: leading,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );
}
