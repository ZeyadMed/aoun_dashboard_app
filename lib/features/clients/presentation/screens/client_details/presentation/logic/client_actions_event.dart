import 'package:equatable/equatable.dart';

/// أكشنز العميل اللي محتاجة `Clients.FullAccess`.
enum ClientAction { toggleActive, delete, changePassword }

sealed class ClientActionsEvent extends Equatable {
  final int id;

  const ClientActionsEvent(this.id);

  ClientAction get action;

  @override
  List<Object?> get props => [id];
}

/// تفعيل أو تعطيل. العميل المعطّل مش بيقدر يدخل تطبيق العملاء.
class ToggleClientActiveEvent extends ClientActionsEvent {
  const ToggleClientActiveEvent(super.id);

  @override
  ClientAction get action => ClientAction.toggleActive;
}

/// حذف — بيفشل لو العميل عنده عقود أو طلبات.
class DeleteClientEvent extends ClientActionsEvent {
  const DeleteClientEvent(super.id);

  @override
  ClientAction get action => ClientAction.delete;
}

/// تغيير كلمة المرور (6 حروف على الأقل).
class ChangeClientPasswordEvent extends ClientActionsEvent {
  final String newPassword;

  const ChangeClientPasswordEvent(super.id, {required this.newPassword});

  @override
  ClientAction get action => ClientAction.changePassword;

  @override
  List<Object?> get props => [id, newPassword];
}
