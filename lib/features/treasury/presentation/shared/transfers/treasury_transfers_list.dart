import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/service_locator/init/init.dart';
import '../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../models/treasury_transfer_model.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_actions_listener.dart';
import 'logic/treasury_transfers_bloc.dart';
import 'transfer_direction_toggle.dart';
import 'transfers_body.dart';

/// تحويلات خزنة معيّنة ([treasuryId]) — صادر أو وارد — أو كل التحويلات
/// (`null`). مستقلة بالـ blocs بتاعتها وتنفع جوه `TabBarView`.
class TreasuryTransfersList extends StatelessWidget {
  const TreasuryTransfersList({super.key, this.treasuryId});

  final int? treasuryId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TreasuryTransfersBloc>(
          create: (_) => getIt<TreasuryTransfersBloc>()
            ..add(
              FilterTransfersEvent(TransfersFilter(fromTreasuryId: treasuryId)),
            ),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
      ],
      child: TreasuryActionsListener(
        onlyDeletes: true,
        child: PagedSearchListener<TreasuryTransfersBloc, TreasuryTransfer>(
          child: treasuryId == null
              ? const TransfersBody()
              : _DirectedTransfers(treasuryId: treasuryId!),
        ),
      ),
    );
  }
}

class _DirectedTransfers extends StatefulWidget {
  const _DirectedTransfers({required this.treasuryId});

  final int treasuryId;

  @override
  State<_DirectedTransfers> createState() => _DirectedTransfersState();
}

class _DirectedTransfersState extends State<_DirectedTransfers> {
  TransferDirection _direction = TransferDirection.outgoing;

  void _onChanged(TransferDirection direction) {
    if (direction == _direction) return;
    setState(() => _direction = direction);
    context.read<TreasuryTransfersBloc>().add(
      FilterTransfersEvent(
        direction == TransferDirection.outgoing
            ? TransfersFilter(fromTreasuryId: widget.treasuryId)
            : TransfersFilter(toTreasuryId: widget.treasuryId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TransferDirectionToggle(value: _direction, onChanged: _onChanged),
        const Expanded(child: TransfersBody()),
      ],
    );
  }
}
