import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../treasury_details/presentation/logic/treasury_details_bloc.dart';

/// بيجيب الخزنة قبل فتح فورم التعديل (لو الشاشة اتفتحت من غير `extra` —
/// رابط مباشر مثلاً).
class TreasuryFormLoader extends StatelessWidget {
  const TreasuryFormLoader({
    super.key,
    required this.treasuryId,
    required this.builder,
  });

  final int treasuryId;
  final Widget Function(Treasury treasury) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TreasuryDetailsBloc>(
      create: (_) =>
          getIt<TreasuryDetailsBloc>()
            ..add(LoadTreasuryDetailsEvent(treasuryId)),
      child: BlocBuilder<TreasuryDetailsBloc, TreasuryDetailsState>(
        // بعد ما البيانات توصل الفورم بيفضل زي ما هو (من غير ما يتبني تاني
        // مع أي تحديث).
        buildWhen: (p, c) => p.data == null,
        builder: (context, state) {
          final treasury = state.data;
          if (treasury != null) return builder(treasury);
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<TreasuryDetailsBloc>().add(
                LoadTreasuryDetailsEvent(treasuryId),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator.adaptive());
        },
      ),
    );
  }
}
