import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../shareholder_details/presentation/logic/shareholder_details_bloc.dart';

/// بيجيب المساهم قبل فورم التعديل لو الشاشة اتفتحت من غير `extra`.
class ShareholderFormLoader extends StatelessWidget {
  const ShareholderFormLoader({
    super.key,
    required this.shareholderId,
    required this.builder,
  });

  final int shareholderId;
  final Widget Function(Shareholder shareholder) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ShareholderDetailsBloc>(
      create: (_) =>
          getIt<ShareholderDetailsBloc>(param1: shareholderId, param2: null)
            ..add(const LoadShareholderDetailsEvent()),
      child: BlocBuilder<ShareholderDetailsBloc, ShareholderDetailsState>(
        buildWhen: (p, c) => p.data == null,
        builder: (context, state) {
          final shareholder = state.data;
          if (shareholder != null) return builder(shareholder);
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<ShareholderDetailsBloc>().add(
                const LoadShareholderDetailsEvent(),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator.adaptive());
        },
      ),
    );
  }
}
