import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'shareholder_styles.dart';

/// دايرة الأيقونة على شمال/يمين صف الحركة.
class MovementIcon extends StatelessWidget {
  const MovementIcon({super.key, required this.style});

  final MovementStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(style.icon, size: 20.sp, color: style.color),
    );
  }
}
