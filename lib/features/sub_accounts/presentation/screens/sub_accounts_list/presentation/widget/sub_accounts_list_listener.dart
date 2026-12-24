import 'package:flutter/material.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../shared/sub_account_actions_listener.dart';
import '../logic/sub_accounts_list_bloc.dart';

/// - الحذف نجح أو فشل → رسالة (الليستة بتتحدّث لوحدها).
/// - التحديث فشل والليستة القديمة ظاهرة → SnackBar.
class SubAccountsListListener extends StatelessWidget {
  const SubAccountsListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SubAccountActionsListener(
      child: PagedSearchListener<SubAccountsListBloc, SubAccount>(child: child),
    );
  }
}
