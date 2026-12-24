import 'package:equatable/equatable.dart';

/// حذف المندوب وحساب دخوله وخزنة أرباحه — يا كله يا مفيش.
class DeleteRepresentativeEvent extends Equatable {
  final int id;

  const DeleteRepresentativeEvent(this.id);

  @override
  List<Object?> get props => [id];
}
