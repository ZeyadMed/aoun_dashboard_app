import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../logic/capital_classifications_bloc.dart';
import '../widget/voucher_edit_blocked_view.dart';
import '../widget/voucher_form_loader.dart';
import '../widget/voucher_form_view.dart';

/// سند يدوي جديد ([voucherId] = `null`) أو تعديل أي سند — محتاج
/// `Vouchers.FullAccess`. التعديل كمان محتاج `canEdit` ودور يسمح بمصدره.
class VoucherFormScreen extends StatelessWidget {
  const VoucherFormScreen({super.key, this.voucherId, this.initial});

  final int? voucherId;

  /// السند من الليستة أو التفاصيل. لو `null` في التعديل،
  /// [VoucherFormLoader] بيجيبه الأول.
  final Voucher? initial;

  bool get _isEdit => voucherId != null;

  static bool _canEdit(Voucher v) =>
      v.canEdit &&
      !v.isGroup &&
      getIt<PermissionsService>().canChangeTreasuryEntry(v.referenceType);

  Widget _form(Voucher? voucher) {
    if (voucher != null && !_canEdit(voucher)) {
      return VoucherEditBlockedView(voucher: voucher);
    }
    return MultiBlocProvider(
      providers: [
        BlocProvider<TreasuriesBloc>(
          create: (_) =>
              getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
        // بيتحمّل أول ما المستخدم يختار "مساهم".
        BlocProvider<CapitalClassificationsBloc>(
          create: (_) =>
              getIt<CapitalClassificationsBloc>()
                ..add(const LoadCapitalClassificationsEvent()),
        ),
      ],
      child: VoucherFormView(voucher: voucher),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'vouchers.edit_title' : 'vouchers.create_title';

    if (!getIt<PermissionsService>().canManageVouchers) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: _isEdit && initial == null
          ? VoucherFormLoader(voucherId: voucherId!, builder: _form)
          : _form(initial),
    );
  }
}
