import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/financial_separation_bloc.dart';
import 'separation_net_position_card.dart';
import 'separation_sections.dart';

/// جسم الشاشة: تحميل / خطأ / الأرقام مع السحب للتحديث.
class FinancialSeparationBody extends StatelessWidget {
  const FinancialSeparationBody({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<FinancialSeparationBloc>()
      ..add(const LoadFinancialSeparationEvent());
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinancialSeparationBloc, FinancialSeparationState>(
      builder: (context, state) {
        final data = state.data;
        if (data == null) {
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<FinancialSeparationBloc>().add(
                const LoadFinancialSeparationEvent(),
              ),
            );
          }
          return const AppLoadingListView(itemCount: 4, height: 140);
        }

        final horizontal = context.contentHorizontalPadding(16.w);
        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontal,
              12.h,
              horizontal,
              32.h,
            ),
            children: [
              SeparationNetPositionCard(value: data.netFinancialPosition),
              SizedBox(height: 16.h),
              SeparationAssetsSection(data: data),
              SizedBox(height: 12.h),
              SeparationLiabilitiesSection(data: data),
              SizedBox(height: 12.h),
              SeparationCapitalSection(data: data),
            ],
          ),
        );
      },
    );
  }
}
