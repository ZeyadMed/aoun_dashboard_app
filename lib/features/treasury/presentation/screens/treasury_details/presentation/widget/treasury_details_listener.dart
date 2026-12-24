import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/treasury_actions_listener.dart';
import '../logic/treasury_details_bloc.dart';
import 'treasury_delete_failed_dialog.dart';

/// - الحذف نجح → رسالة ورجوع (الليستة بتتحدّث لوحدها).
/// - الحذف اترفض والخزنة مفعّلة → رسالة السيرفر وزرار "إيقاف الخزنة"
///   (PUT بنفس البيانات و `isActive: false`).
/// - تحديث الهيدر فشل والبيانات القديمة ظاهرة → SnackBar (الـ 404 بيتعرض
///   مكان الشاشة).
class TreasuryDetailsListener extends StatelessWidget {
  const TreasuryDetailsListener({super.key, required this.child});

  final Widget child;

  /// رفض من السيرفر (مش مشكلة نت أو صلاحية) — غالباً "عليها حركات أو سندات".
  static bool _isRejection(Failure? failure) =>
      // الرفض من السيرفر (400) بيرجع `ValidationFailure`. الـ timeout والنت
      // بيرجعوا `ServerFailure`، ودول مش سبب لعرض "إيقاف الخزنة".
      failure is ValidationFailure;

  void _onDeleted(BuildContext context, TreasuryActionsState state) {
    if (!(state.data?.isDelete ?? false)) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.treasuries);
    }
  }

  bool _onFailure(BuildContext context, TreasuryActionsState state) {
    final treasury = context.read<TreasuryDetailsBloc>().state.data;
    if (state.data is! DeleteTreasuryAction ||
        treasury == null ||
        !treasury.isActive ||
        !_isRejection(state.failure)) {
      return false;
    }
    unawaited(_offerDeactivate(context, treasury, state.errorMessage));
    return true;
  }

  Future<void> _offerDeactivate(
    BuildContext context,
    Treasury treasury,
    String? message,
  ) async {
    final actions = context.read<TreasuryActionsBloc>();
    final deactivate = await TreasuryDeleteFailedDialog.show(
      context,
      message: message ?? 'common.error'.tr(),
    );
    if (!deactivate) return;
    actions.add(
      RunTreasuryActionEvent(
        UpdateTreasuryAction(
          treasury.id,
          TreasuryFormRequest.from(treasury, isActive: false),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TreasuryDetailsBloc, TreasuryDetailsState>(
      listenWhen: (p, c) =>
          p.status != c.status &&
          c.status == Status.failure &&
          c.data != null &&
          c.failure is! NotFoundFailure,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: TreasuryActionsListener(
        onSuccess: _onDeleted,
        onFailure: _onFailure,
        child: child,
      ),
    );
  }
}
