import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/treasuries_bloc.dart';

/// التحديث فشل والبيانات القديمة لسه ظاهرة → SnackBar (من غير ما الليستة
/// تتفضّى).
class TreasuriesListListener extends StatelessWidget {
  const TreasuriesListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TreasuriesBloc, TreasuriesState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == Status.failure && c.data != null,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
