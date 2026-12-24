import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/warehouses_summary_bloc.dart';

/// رسالة لو التحديث فشل والملخص القديم لسه ظاهر.
class WarehousesListener extends StatelessWidget {
  const WarehousesListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WarehousesSummaryBloc, WarehousesSummaryState>(
      listenWhen: (p, c) =>
          p.status != c.status &&
          c.status == Status.failure &&
          (c.data?.isNotEmpty ?? false),
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
