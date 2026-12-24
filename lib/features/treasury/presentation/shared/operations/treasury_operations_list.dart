import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/service_locator/init/init.dart';
import '../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../models/treasury_operation_model.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_actions_listener.dart';
import 'logic/treasury_operations_bloc.dart';
import 'operations_body.dart';

/// حركات خزنة معيّنة ([treasuryId]) أو كل الخزن المسموحة (`null`).
///
/// مستقلة بالـ blocs بتاعتها — تنفع جوه `TabBarView` أو كـ body شاشة.
/// لو [treasuryId] بيتغيّر، اديها `key` جديد عشان تبدأ من الأول.
class TreasuryOperationsList extends StatelessWidget {
  const TreasuryOperationsList({super.key, this.treasuryId});

  final int? treasuryId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TreasuryOperationsBloc>(
          create: (_) =>
              getIt<TreasuryOperationsBloc>()
                ..add(ScopeOperationsEvent(treasuryId)),
        ),
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
      ],
      child: const TreasuryActionsListener(
        onlyDeletes: true,
        child: PagedSearchListener<TreasuryOperationsBloc, TreasuryOperation>(
          child: OperationsBody(),
        ),
      ),
    );
  }
}
