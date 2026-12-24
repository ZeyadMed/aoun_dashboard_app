import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../models/commission_payout_model.dart';
import 'commission_payout_form.dart';
import 'logic/commission_payout_actions_bloc.dart';

/// BottomSheet صرف عمولة، أو تعديل سند موجود ([payout]).
///
/// بعد النجاح الشيت بتتقفل، والخزن وكشف الحساب وسجل الصرف بيتحدّثوا
/// لوحدهم عن طريق `RepresentativesChangeNotifier`.
abstract final class CommissionPayoutSheet {
  const CommissionPayoutSheet._();

  /// [outstanding] = العمولة المستحقة لو معروفة. في التعديل الحد الأقصى
  /// = المستحق + مبلغ السند نفسه (السيرفر بيحسبه من غير السند).
  ///
  /// بترجع `true` لو الحفظ نجح.
  static Future<bool> show(
    BuildContext context, {
    required int representativeId,
    required String representativeName,
    num? outstanding,
    CommissionPayout? payout,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<CommissionPayoutActionsBloc>(
            create: (_) => getIt<CommissionPayoutActionsBloc>(),
          ),
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>()
              ..add(const LoadContractLookupsEvent({LookupType.treasuries})),
          ),
        ],
        child: _CommissionPayoutListener(
          child: CommissionPayoutForm(
            representativeId: representativeId,
            representativeName: representativeName,
            outstanding: outstanding,
            payout: payout,
          ),
        ),
      ),
    );

    if (saved == true && context.mounted) {
      AppSnack.success(
        context,
        (payout == null
                ? 'representatives.payout_success'
                : 'representatives.payout_updated')
            .tr(),
      );
    }
    return saved == true;
  }
}

/// النجاح بيقفل الشيت. الخطأ بيتعرض جوه الفورم نفسه (الـ SnackBar بيبقى
/// ورا الشيت).
class _CommissionPayoutListener extends StatelessWidget {
  const _CommissionPayoutListener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CommissionPayoutActionsBloc,
        CommissionPayoutActionsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      child: child,
    );
  }
}
