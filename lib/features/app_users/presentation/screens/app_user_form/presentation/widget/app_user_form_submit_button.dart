import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/app_user_form_bloc.dart';

class AppUserFormSubmitButton extends StatelessWidget {
  const AppUserFormSubmitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUserFormBloc, AppUserFormState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) => AppSubmitButton(
        label: 'common.save'.tr(),
        loading:
            state.status == Status.loading || state.status == Status.success,
        onPressed: onPressed,
      ),
    );
  }
}
