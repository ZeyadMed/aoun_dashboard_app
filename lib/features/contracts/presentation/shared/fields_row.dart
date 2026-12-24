import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/extensions.dart';

/// حقلين (أو أكتر) جنب بعض، وتحت بعض على الموبايل الصغير عشان كل حقل
/// ياخد عرض كفاية لعنوانه ورقمه.
class FieldsRow extends StatelessWidget {
  const FieldsRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (context.isSmallMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14.h,
        children: children,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.w,
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}
