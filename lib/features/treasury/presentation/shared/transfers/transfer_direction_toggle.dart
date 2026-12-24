import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// اتجاه التحويلات في شاشة خزنة: صادر منها أو وارد ليها.
enum TransferDirection { outgoing, incoming }

/// "صادر / وارد" — الـ API بياخد `fromTreasuryId` أو `toTreasuryId` بس.
class TransferDirectionToggle extends StatelessWidget {
  const TransferDirectionToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TransferDirection value;
  final ValueChanged<TransferDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        horizontal,
        12.h,
        horizontal,
        12.h,
      ),
      child: SegmentedButton<TransferDirection>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: TransferDirection.outgoing,
            icon: Icon(Icons.north_east, size: 16.sp),
            label: Text('transfers.outgoing'.tr(), style: AppTextTheme.caption),
          ),
          ButtonSegment(
            value: TransferDirection.incoming,
            icon: Icon(Icons.south_west, size: 16.sp),
            label: Text('transfers.incoming'.tr(), style: AppTextTheme.caption),
          ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
