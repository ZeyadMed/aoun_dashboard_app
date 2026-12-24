import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/supplier_model.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../logic/suppliers_list_bloc.dart';

/// - الحذف نجح → رسالة (الليستة بتتحدّث لوحدها).
/// - الحذف فشل → رسالة السيرفر ("لا يمكن حذف المورد لوجود فواتير...").
/// - التحديث فشل والليستة القديمة ظاهرة → SnackBar.
class SuppliersListListener extends StatelessWidget {
  const SuppliersListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupplierActionsBloc, SupplierActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            AppSnack.success(
              context,
              state.metadata['message'] as String? ?? 'suppliers.deleted'.tr(),
            );
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: PagedSearchListener<SuppliersListBloc, SupplierListItem>(
        child: child,
      ),
    );
  }
}
