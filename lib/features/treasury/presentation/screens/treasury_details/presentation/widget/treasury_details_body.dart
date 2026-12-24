import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/operations/treasury_operations_list.dart';
import '../../../../shared/transfers/treasury_transfers_list.dart';
import '../logic/treasury_details_bloc.dart';
import 'treasury_details_header.dart';

/// الهيدر ثابت فوق، وتحته التبويبات، وكل تبويب ليستة بـ scroll لوحدها
/// (`Column` + `Expanded(TabBarView)`).
///
/// - أول تحميل من غير بيانات → تحميل أو خطأ.
/// - 404 ("الخزنة غير موجودة.") → رسالة السيرفر حتى لو فيه بيانات قديمة.
class TreasuryDetailsBody extends StatelessWidget {
  const TreasuryDetailsBody({super.key, required this.treasuryId});

  final int treasuryId;

  static bool _notFound(TreasuryDetailsState s) =>
      s.status == Status.failure && s.failure is NotFoundFailure;

  /// بيتبني تاني بس لما شكل الشاشة يتغيّر — عشان التبويبات متتبنيش مع كل
  /// تحديث للرصيد.
  static int _phase(TreasuryDetailsState s) {
    if (_notFound(s)) return 0;
    if (s.data != null) return 1;
    return s.status == Status.failure ? 2 : 3;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuryDetailsBloc, TreasuryDetailsState>(
      buildWhen: (p, c) => _phase(p) != _phase(c),
      builder: (context, state) {
        switch (_phase(state)) {
          case 0 || 2:
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<TreasuryDetailsBloc>().add(
                LoadTreasuryDetailsEvent(treasuryId),
              ),
            );
          case 3:
            return const Center(child: CircularProgressIndicator.adaptive());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreasuryDetailsHeader(),
            const _TabBar(),
            Expanded(
              child: TabBarView(
                children: [
                  TreasuryOperationsList(treasuryId: treasuryId),
                  TreasuryTransfersList(treasuryId: treasuryId),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgPrimary,
      padding: EdgeInsets.symmetric(
        horizontal: context.contentHorizontalPadding(0),
      ),
      child: TabBar(
        labelStyle: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
        unselectedLabelStyle: AppTextTheme.body2,
        labelColor: AppColors.mainAppColor,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.mainAppColor,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.border,
        tabs: [
          Tab(text: 'treasuries.tab_operations'.tr()),
          Tab(text: 'treasuries.tab_transfers'.tr()),
        ],
      ),
    );
  }
}
