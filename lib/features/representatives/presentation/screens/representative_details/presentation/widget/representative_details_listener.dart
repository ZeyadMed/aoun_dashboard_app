import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/commission_payout_card.dart';
import '../../../commission_payouts/presentation/logic/commission_payouts_bloc.dart';
import '../logic/representative_actions_bloc.dart';
import '../logic/representative_details_bloc.dart';
import 'delete_representative_dialog.dart';

/// - أول ما بيانات المندوب توصل، سجل الصرف بيتقصر عليه.
/// - الحذف نجح → رسالة ورجوع (الليستة بتتحدّث لوحدها).
/// - الحذف فشل → رسالة السيرفر في ديالوج بيقترح "تغيير الحالة لغير نشط".
/// - التحديث فشل والبيانات القديمة ظاهرة → SnackBar.
class RepresentativeDetailsListener extends StatelessWidget {
  const RepresentativeDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<RepresentativeDetailsBloc, RepresentativeDetailsState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            final rep = state.data;
            if (state.status == Status.success && rep != null) {
              context.read<CommissionPayoutsBloc>().add(
                    ScopePayoutsEvent(
                      representativeId: rep.id,
                      phoneNumber: rep.phoneNumber,
                    ),
                  );
            } else if (state.status == Status.failure && rep != null) {
              AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
            }
          },
        ),
        BlocListener<RepresentativeActionsBloc, RepresentativeActionsState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) async {
            switch (state.status) {
              case Status.success:
                AppSnack.success(context, 'representatives.deleted'.tr());
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRouter.representatives);
                }

              case Status.failure:
                final rep = context.read<RepresentativeDetailsBloc>().state.data;
                if (rep == null) return;
                final choice = await DeleteRepresentativeDialog.show(
                  context,
                  name: rep.fullName,
                  message: state.errorMessage ?? 'common.error'.tr(),
                  allowDelete: false,
                );
                if (choice == DeleteRepresentativeChoice.deactivate &&
                    context.mounted) {
                  await context.push(
                    AppRouter.representativeEditPath(rep.id, deactivate: true),
                    extra: rep,
                  );
                }

              default:
                break;
            }
          },
        ),
      ],
      child: CommissionPayoutDeleteListener(child: child),
    );
  }
}
