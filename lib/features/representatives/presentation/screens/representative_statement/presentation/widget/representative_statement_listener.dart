import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/representative_statement_bloc.dart';

/// رسالة لو التحديث فشل والكشف القديم لسه ظاهر.
class RepresentativeStatementListener extends StatelessWidget {
  const RepresentativeStatementListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<RepresentativeStatementBloc,
        RepresentativeStatementState>(
      listenWhen: (p, c) =>
          p.status != c.status &&
          c.status == Status.failure &&
          c.data != null,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
