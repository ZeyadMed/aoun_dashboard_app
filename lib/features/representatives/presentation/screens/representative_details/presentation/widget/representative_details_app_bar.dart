import 'package:flutter/material.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/representative_model.dart';
import 'representative_details_menu.dart';

/// AppBar ثابت فيه اسم المندوب وقايمة الأكشنز.
class RepresentativeDetailsAppBar extends StatelessWidget {
  const RepresentativeDetailsAppBar({super.key, this.representative});

  /// `null` أثناء أول تحميل.
  final Representative? representative;

  @override
  Widget build(BuildContext context) {
    final rep = representative;
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.bgPrimary,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      title: Text(
        rep?.fullName ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.h4,
      ),
      actions: [if (rep != null) RepresentativeDetailsMenu(representative: rep)],
    );
  }
}
