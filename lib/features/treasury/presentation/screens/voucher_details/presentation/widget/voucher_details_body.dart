import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/treasury_widgets.dart';
import '../../../../shared/vouchers/logic/voucher_details_bloc.dart';
import 'voucher_details_actions.dart';
import 'voucher_details_sections.dart';
import 'voucher_receipt_header.dart';

/// محتوى الإيصال بكل حالاته: تحميل، خطأ (404 "السند غير موجود.")، والسند.
class VoucherDetailsBody extends StatelessWidget {
  const VoucherDetailsBody({super.key, required this.voucherId});

  final int voucherId;

  Future<void> _refresh(VoucherDetailsBloc bloc) async {
    bloc.add(LoadVoucherDetailsEvent(voucherId, silent: true));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VoucherDetailsBloc, VoucherDetailsState>(
      builder: (context, state) {
        final bloc = context.read<VoucherDetailsBloc>();
        final voucher = state.data;

        if (voucher == null) {
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => bloc.add(LoadVoucherDetailsEvent(voucherId)),
            );
          }
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        final horizontal = context.contentHorizontalPadding(16.w);

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontal,
              8.h,
              horizontal,
              24.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14.h,
              children: [
                VoucherReceiptHeader(voucher: voucher),
                if (!voucher.canEdit || voucher.isGroup)
                  TreasuryBanner.info(
                    message: (voucher.editHint?.trim().isNotEmpty ?? false)
                        ? voucher.editHint!.trim()
                        : 'treasury_common.edited_from_origin'.tr(),
                  ),
                VoucherDetailsInfo(voucher: voucher),
                if (voucher.installmentAllocations.isNotEmpty)
                  VoucherAllocationsSection(
                    allocations: voucher.installmentAllocations,
                  ),
                if (voucher.isGroup && voucher.groupLines.isNotEmpty)
                  VoucherGroupSection(lines: voucher.groupLines),
                VoucherDetailsActions(voucher: voucher),
              ],
            ),
          ),
        );
      },
    );
  }
}
