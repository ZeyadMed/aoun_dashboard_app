import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../../../../../models/representative_statement_model.dart';
import '../logic/representative_statement_bloc.dart';

/// SliverAppBar فيه اسم المندوب والرصيد الحقيقي (أحمر لو سالب). للأدمن
/// زرار بيغيّر المندوب أو يختار "الإدارة".
class StatementAppBar extends StatelessWidget {
  const StatementAppBar({super.key, required this.isMine, this.statement});

  final bool isMine;

  /// `null` أثناء أول تحميل.
  final RepresentativeStatement? statement;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<RepresentativeStatementBloc>();
    final picked = await LookupPickerSheet.show(
      context,
      title: 'representatives.choose_representative'.tr(),
      type: LookupType.representatives,
      selectedId: bloc.representativeId,
    );
    final id = picked?.value?.id;
    if (id != null) bloc.add(SelectStatementRepresentativeEvent(id));
  }

  @override
  Widget build(BuildContext context) {
    final rep = statement?.representative;
    final name = rep == null
        ? ''
        : (rep.id == 0 && !isMine
            ? 'representatives.management'.tr()
            : rep.fullName);
    final title =
        isMine ? 'representatives.my_account' : 'representatives.statement_title';
    final topInset = MediaQuery.of(context).padding.top;

    return SliverAppBar(
      pinned: true,
      expandedHeight: kToolbarHeight + 92.h,
      backgroundColor: AppColors.mainAppColor,
      foregroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      title: AppBarTitle(
        title.tr(),
        style: AppTextTheme.h4.copyWith(color: AppColors.whiteColor),
      ),
      actions: [
        if (!isMine)
          IconButton(
            tooltip: 'representatives.choose_representative'.tr(),
            onPressed: () => _pick(context),
            icon: Icon(Icons.swap_horiz_rounded, size: 24.sp),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
          padding: EdgeInsetsDirectional.fromSTEB(
            16.w,
            topInset + kToolbarHeight,
            16.w,
            12.h,
          ),
          alignment: AlignmentDirectional.bottomStart,
          child: rep == null
              ? const SizedBox.shrink()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1Bold.copyWith(
                        color: AppColors.whiteColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'representatives.real_balance'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.whiteColor.withValues(alpha: 0.8),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        AppFormat.money(rep.treasuryBalance),
                        maxLines: 1,
                        style: AppTextTheme.h2.copyWith(
                          color: rep.treasuryBalance < 0
                              ? AppColors.redLight
                              : AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
