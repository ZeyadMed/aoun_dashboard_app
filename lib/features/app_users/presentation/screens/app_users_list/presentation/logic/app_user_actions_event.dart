import 'package:equatable/equatable.dart';

/// حذف مستخدم. لو مربوط بمندوب السيرفر بيرفض (400).
class DeleteAppUserEvent extends Equatable {
  final String id;

  const DeleteAppUserEvent(this.id);

  @override
  List<Object?> get props => [id];
}
