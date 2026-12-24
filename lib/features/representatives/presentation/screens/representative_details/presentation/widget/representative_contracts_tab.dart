import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/statement_contract_card.dart';
import '../../../representative_statement/presentation/logic/representative_statement_bloc.dart';

/// تبويب العقود (من `{id}/statement`)، وزرار "كشف الحساب الكامل" فوق.
class RepresentativeContractsTab extends StatelessWidget {
  const RepresentativeContractsTab({super.key, required this.representative});

  final Representative representative;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return BlocBuilder<RepresentativeStatementBloc,
        RepresentativeStatementState>(
      builder: (context, state) {
        final bloc = context.read<RepresentativeStatementBloc>();
        final contracts = state.data?.contracts.data ?? const [];

        final Widget content;
        if (contracts.isEmpty) {
          content = SliverToBoxAdapter(
            child: switch (state.status) {
              Status.initial || Status.loading => Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child:
                      const Center(child: CircularProgressIndicator.adaptive()),
                ),
              Status.failure => AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => bloc.add(const LoadStatementEvent()),
                ),
              _ => AppEmptyView(
                  title: 'representatives.no_contracts_title'.tr(),
                  subtitle: 'representatives.no_contracts_sub'.tr(),
                  icon: Icons.receipt_long_outlined,
                ),
            },
          );
        } else {
          final showFooter = bloc.hasMore ||
              state.status == Status.isLoadingMore ||
              state.status == Status.isLoadingMoreFailure;
          content = SliverList.separated(
            itemCount: contracts.length + (showFooter ? 1 : 0),
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              if (index >= contracts.length) {
                return LoadMoreIndicator(
                  failed: state.status == Status.isLoadingMoreFailure,
                  onRetry: () => bloc.add(const LoadMoreStatementEvent()),
                );
              }
              return StatementContractCard(contract: contracts[index]);
            },
          );
        }

        return SliverPadding(
          padding:
              EdgeInsetsDirectional.fromSTEB(horizontal, 12.h, horizontal, 0),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: TextButton.icon(
                    onPressed: () => context.push(
                      AppRouter.representativeStatementPath(representative.id),
                    ),
                    icon: Icon(Icons.request_quote_outlined, size: 18.sp),
                    label: Text(
                      'representatives.full_statement'.tr(),
                      style: AppTextTheme.body2.copyWith(
                        color: AppColors.mainAppColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              content,
            ],
          ),
        );
      },
    );
  }
}
