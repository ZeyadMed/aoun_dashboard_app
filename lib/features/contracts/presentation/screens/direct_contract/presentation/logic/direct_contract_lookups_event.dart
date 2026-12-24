import 'package:equatable/equatable.dart';

/// بيحمّل قوايم العقد المباشر بالتوازي.
///
/// شاشة فاتورة المورد محتاجة الموردين والخزن بس، فبتقفل الباقي.
class LoadDirectContractLookupsEvent extends Equatable {
  final bool clients;
  final bool representatives;

  /// `true`: من السيرفر حتى لو الخزن/الموردين في الكاش.
  final bool refresh;

  const LoadDirectContractLookupsEvent({
    this.clients = true,
    this.representatives = true,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [clients, representatives, refresh];
}
