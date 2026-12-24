import 'package:equatable/equatable.dart';

import '../../../models/lookup_models.dart';

/// بتحمّل الـ lookups اللي الشاشة محتاجاها.
class LoadContractLookupsEvent extends Equatable {
  final Set<LookupType> types;

  /// `true`: من السيرفر حتى لو موجودة في الكاش (السحب للتحديث).
  final bool refresh;

  const LoadContractLookupsEvent(this.types, {this.refresh = false});

  @override
  List<Object?> get props => [types, refresh];
}
