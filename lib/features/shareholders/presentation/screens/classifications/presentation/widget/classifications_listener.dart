import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/classification_actions_bloc.dart';

/// نتيجة حذف تصنيف (الإضافة والتعديل في الشيت).
class ClassificationsListener extends StatelessWidget {
  const ClassificationsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassificationActionsBloc, ClassificationActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == Status.failure) {
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
        } else if (state.status == Status.success) {
          final message = context.read<ClassificationActionsBloc>().result;
          AppSnack.success(
            context,
            message is String
                ? message
                : 'shareholders.classification_deleted'.tr(),
          );
        }
      },
      child: child,
    );
  }
}
