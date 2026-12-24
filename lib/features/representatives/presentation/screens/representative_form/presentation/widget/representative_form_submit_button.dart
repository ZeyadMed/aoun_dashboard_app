import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/representative_form_bloc.dart';

/// زرار الحفظ — بيتقفل ويعرض تحميل أثناء الطلب وبعد النجاح.
class RepresentativeFormSubmitButton extends StatelessWidget {
  const RepresentativeFormSubmitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RepresentativeFormBloc, RepresentativeFormState>(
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
