import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../representative_details/presentation/logic/representative_details_bloc.dart';

/// بيجيب بيانات المندوب قبل فتح فورم التعديل (لو الشاشة اتفتحت من غير
/// `extra` — رابط مباشر مثلاً).
class RepresentativeFormLoader extends StatelessWidget {
  const RepresentativeFormLoader({
    super.key,
    required this.representativeId,
    required this.builder,
  });

  final int representativeId;
  final Widget Function(Representative representative) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RepresentativeDetailsBloc>(
      create: (_) => getIt<RepresentativeDetailsBloc>()
        ..add(LoadRepresentativeDetailsEvent(representativeId)),
      child: BlocBuilder<RepresentativeDetailsBloc, RepresentativeDetailsState>(
        builder: (context, state) {
          final rep = state.data;
          if (rep != null) return builder(rep);
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context
                  .read<RepresentativeDetailsBloc>()
                  .add(LoadRepresentativeDetailsEvent(representativeId)),
            );
          }
          return const Center(child: CircularProgressIndicator.adaptive());
        },
      ),
    );
  }
}
