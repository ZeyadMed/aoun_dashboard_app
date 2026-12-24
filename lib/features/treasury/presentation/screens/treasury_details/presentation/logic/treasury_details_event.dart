import 'package:equatable/equatable.dart';

import '../../../../../models/treasury_model.dart';

/// بيجيب الخزنة (`GET treasuries/{id}`).
///
/// - [initial]: بيانات جاية من الليستة بتظهر على طول لحد ما الطلب يرجع.
/// - [silent]: بيسيب البيانات الحالية ظاهرة (تحديث بعد عملية).
class LoadTreasuryDetailsEvent extends Equatable {
  final int id;
  final Treasury? initial;
  final bool silent;

  const LoadTreasuryDetailsEvent(this.id, {this.initial, this.silent = false});

  @override
  List<Object?> get props => [id, initial, silent];
}
