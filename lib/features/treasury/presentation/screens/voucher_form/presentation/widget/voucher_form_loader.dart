import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/vouchers/logic/voucher_details_bloc.dart';

/// بيجيب السند قبل فتح فورم التعديل (لو الشاشة اتفتحت من غير `extra`).
class VoucherFormLoader extends StatelessWidget {
  const VoucherFormLoader({
    super.key,
    required this.voucherId,
    required this.builder,
  });

  final int voucherId;
  final Widget Function(Voucher voucher) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VoucherDetailsBloc>(
      create: (_) =>
          getIt<VoucherDetailsBloc>()..add(LoadVoucherDetailsEvent(voucherId)),
      child: BlocBuilder<VoucherDetailsBloc, VoucherDetailsState>(
        // أول ما السند يوصل الفورم بيتبني، ومش بيتبني تاني مع أي تحديث.
        buildWhen: (p, c) => p.data == null,
        builder: (context, state) {
          final voucher = state.data;
          if (voucher != null) return builder(voucher);
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<VoucherDetailsBloc>().add(
                LoadVoucherDetailsEvent(voucherId),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator.adaptive());
        },
      ),
    );
  }
}
