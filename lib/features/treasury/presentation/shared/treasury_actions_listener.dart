import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/widgets/widgets.dart';
import 'logic/treasury_actions_bloc.dart';

/// رسالة نتيجة أي عملية من [TreasuryActionsBloc]: رسالة السيرفر (أو
/// [TreasuryAction.successKey]) في النجاح، ورسالة الخطأ في الفشل.
///
/// للشاشات اللي العمليات فيها من غير فورم (الحذف من كارت أو BottomSheet
/// تفاصيل). الفورم اللي في شيت بيعرض الخطأ جواه (الـ SnackBar بيبقى ورا
/// الشيت)، فاستخدم [onlyDeletes] في الشاشة اللي وراه.
class TreasuryActionsListener extends StatelessWidget {
  const TreasuryActionsListener({
    super.key,
    required this.child,
    this.onlyDeletes = false,
    this.onSuccess,
    this.onFailure,
  });

  final Widget child;

  /// يسمع للحذف بس.
  final bool onlyDeletes;

  /// بعد رسالة النجاح (قفل الشاشة مثلاً).
  final void Function(BuildContext context, TreasuryActionsState state)?
  onSuccess;

  /// بدل رسالة الخطأ الافتراضية (عرض "إيقاف الخزنة" بدل الحذف مثلاً).
  /// ترجع `true` لو اتعاملت مع الخطأ.
  final bool Function(BuildContext context, TreasuryActionsState state)?
  onFailure;

  /// رسالة النجاح: السيرفر الأول، وإلا الترجمة.
  static String successMessage(TreasuryActionsState state) {
    final server = state.metadata['message'];
    if (server is String && server.isNotEmpty) return server;
    return state.data?.successKey.tr() ?? 'common.success'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TreasuryActionsBloc, TreasuryActionsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == Status.success ||
              current.status == Status.failure) &&
          (!onlyDeletes || (current.data?.isDelete ?? false)),
      listener: (context, state) {
        if (state.status == Status.success) {
          AppSnack.success(context, successMessage(state));
          onSuccess?.call(context, state);
          return;
        }
        if (onFailure?.call(context, state) ?? false) return;
        AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
      },
      child: child,
    );
  }
}
