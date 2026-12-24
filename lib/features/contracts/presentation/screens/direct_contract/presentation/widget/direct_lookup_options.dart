import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../models/lookup_models.dart';
import '../../../../shared/direct/direct_select.dart';
import '../../data/direct_contract_model_request.dart';
import '../logic/direct_contract_lookups_bloc.dart';

/// القوايم من [DirectContractLookupsBloc] في شكل اختيارات.
extension DirectLookupsX on BuildContext {
  DirectContractLookups get directLookups =>
      select<DirectContractLookupsBloc, DirectContractLookups>(
        (bloc) => bloc.state.data ?? const DirectContractLookups(),
      );
}

abstract final class DirectLookupOptions {
  const DirectLookupOptions._();

  static List<DirectOption> clients(DirectContractLookups lookups) => [
    for (final client in lookups.clients)
      DirectOption(id: client.id, label: client.name, hint: client.phone),
  ];

  /// الخزن زي ما السيرفر رجّعها — ⛔ من غير أي فلترة.
  static List<DirectOption> treasuries(DirectContractLookups lookups) => [
    for (final treasury in lookups.treasuries)
      DirectOption(
        id: treasury.id,
        label: treasury.name,
        hint: treasury.sharedWithAllRepresentatives
            ? 'direct_contract.shared'.tr()
            : null,
      ),
  ];

  static List<DirectOption> items(List<LookupItem> list) => [
    for (final item in list) DirectOption(id: item.id, label: item.name),
  ];
}
