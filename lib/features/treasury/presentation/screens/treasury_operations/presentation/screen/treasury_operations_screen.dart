import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../../../../shared/operations/treasury_operations_list.dart';
import '../widget/operations_treasury_chips.dart';

/// حركات الخزن — `Treasury.View`. فوق: Chips الخزن للفلترة (الكل + كل خزنة).
class TreasuryOperationsScreen extends StatelessWidget {
  const TreasuryOperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'operations.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<TreasuriesBloc>(
      create: (_) => getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
      child: const _TreasuryOperationsView(),
    );
  }
}

class _TreasuryOperationsView extends StatefulWidget {
  const _TreasuryOperationsView();

  @override
  State<_TreasuryOperationsView> createState() =>
      _TreasuryOperationsViewState();
}

class _TreasuryOperationsViewState extends State<_TreasuryOperationsView> {
  /// `null` = كل الخزن.
  int? _treasuryId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'operations.title'),
      body: Column(
        children: [
          OperationsTreasuryChips(
            selectedId: _treasuryId,
            onSelected: (id) => setState(() => _treasuryId = id),
          ),
          Expanded(
            // key جديد مع كل خزنة → bloc جديد بالفلتر الجديد.
            child: TreasuryOperationsList(
              key: ValueKey(_treasuryId),
              treasuryId: _treasuryId,
            ),
          ),
        ],
      ),
    );
  }
}
