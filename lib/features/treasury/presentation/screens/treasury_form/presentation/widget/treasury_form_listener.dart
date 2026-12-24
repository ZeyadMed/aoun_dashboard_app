import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../shared/treasury_actions_listener.dart';

/// نتيجة الحفظ: رسالة السيرفر ("تم إضافة الخزنة بنجاح." مثلاً) والرجوع، أو
/// رسالة الخطأ ("اسم الخزنة مطلوب."، "المندوب غير موجود."...) في SnackBar.
class TreasuryFormListener extends StatelessWidget {
  const TreasuryFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TreasuryActionsListener(
      onSuccess: (context, _) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRouter.treasuries);
        }
      },
      child: child,
    );
  }
}
