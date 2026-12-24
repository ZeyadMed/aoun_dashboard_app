import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/client_collect_bloc.dart';

/// "تحصيل" على مستوى العميل — بيدوّر على عقوده النشطة، والـ listener
/// بيفتح التحصيل على طول أو بيخلّي المستخدم يختار العقد.
class ClientCollectButton extends StatelessWidget {
  const ClientCollectButton({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 14.h, horizontal, 0),
      child: BlocSelector<ClientCollectBloc, ClientCollectState, bool>(
        selector: (state) => state.status == Status.loading,
        builder: (context, loading) => AppSubmitButton(
          label: 'installments.collect'.tr(),
          icon: Icons.payments_outlined,
          color: AppColors.success,
          loading: loading,
          onPressed: () => context
              .read<ClientCollectBloc>()
              .add(FindCollectableContractsEvent(clientId)),
        ),
      ),
    );
  }
}
