import 'package:equatable/equatable.dart';

class LoadPurchaseInvoiceDetailsEvent extends Equatable {
  /// [silent]: البيانات الحالية بتفضل ظاهرة.
  final bool silent;

  const LoadPurchaseInvoiceDetailsEvent({this.silent = false});

  @override
  List<Object?> get props => [silent];
}
