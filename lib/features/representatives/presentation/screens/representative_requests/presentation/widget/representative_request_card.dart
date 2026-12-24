import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../models/commission_payout_model.dart';

/// كارت طلب مندوب: الاسم، والوقت النسبي ("منذ ساعتين")، والوصف في 3
/// سطور مع "المزيد".
class RepresentativeRequestCard extends StatelessWidget {
  const RepresentativeRequestCard({super.key, required this.request});

  final RepresentativeRequest request;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClientAvatar(name: r.representativeName, size: 40),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  r.representativeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1Bold,
                ),
              ),
              SizedBox(width: 8.w),
              Tooltip(
                message: AppFormat.dateTime(r.createdAt),
                child: Text(
                  AppFormat.relative(r.createdAt),
                  style: AppTextTheme.caption,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _ExpandableDescription(text: r.description),
        ],
      ),
    );
  }
}

/// 3 سطور، و"المزيد"/"أقل" لو النص أطول.
class _ExpandableDescription extends StatefulWidget {
  const _ExpandableDescription({required this.text});

  final String text;

  @override
  State<_ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<_ExpandableDescription> {
  static const _collapsedLines = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = AppTextTheme.body2.copyWith(height: 1.6);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : _collapsedLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
            if (overflows)
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Text(
                    (_expanded ? 'common.show_less' : 'common.show_more').tr(),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.mainAppColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
