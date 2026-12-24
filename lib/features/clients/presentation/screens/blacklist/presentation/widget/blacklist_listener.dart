import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../logic/blacklist_bloc.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// بيعرض رسالة لو التحديث فشل والبيانات القديمة لسه ظاهرة.
class BlacklistListener extends StatelessWidget {
  const BlacklistListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BlacklistBloc, BlacklistState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.data.isNotEmpty ?? false),
      listener: (context, state) => AppSnack.error(
        context,
        state.errorMessage ?? 'common.error'.tr(),
      ),
      child: child,
    );
  }
}
