import 'package:flutter/material.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import '../../../../shared/sub_account_actions_listener.dart';
import '../logic/sub_account_transfers_bloc.dart';

/// - حذف تحويل → رسالة (الليستة وأي كشف مفتوح بيتحدّثوا لوحدهم).
/// - التحديث فشل والليستة القديمة ظاهرة → SnackBar.
class SubAccountTransfersListener extends StatelessWidget {
  const SubAccountTransfersListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SubAccountActionsListener(
      child: PagedSearchListener<SubAccountTransfersBloc, SubAccountTransfer>(
        child: child,
      ),
    );
  }
}
