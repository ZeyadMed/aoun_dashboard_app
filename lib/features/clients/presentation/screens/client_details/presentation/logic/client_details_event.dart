import 'package:equatable/equatable.dart';

import '../../../../../models/client_change.dart';

sealed class ClientDetailsEvent extends Equatable {
  const ClientDetailsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل بيانات العميل.
class LoadClientDetailsEvent extends ClientDetailsEvent {
  final int id;

  /// `true` في السحب للتحديث: البيانات الحالية تفضل ظاهرة.
  final bool silent;

  const LoadClientDetailsEvent(this.id, {this.silent = false});

  @override
  List<Object?> get props => [id, silent];
}

/// تغيير حصل على العميل ده في شاشة تانية أو من أكشن.
class ClientDetailsChangedEvent extends ClientDetailsEvent {
  final ClientChange change;

  const ClientDetailsChangedEvent(this.change);

  @override
  List<Object?> get props => [change];
}
