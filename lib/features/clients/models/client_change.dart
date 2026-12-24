import 'dart:async';

import 'package:equatable/equatable.dart';

import 'client_details_model.dart';

/// تغيير حصل على عميل في شاشة تانية (التفاصيل أو الفورم).
///
/// ليستة العملاء بتسمع للتغييرات دي وبتحدّث نفسها محلياً، عشان المستخدم
/// ميفقدش مكانه في الليستة لما يرجع — بغض النظر هو رجع إزاي
/// (زرار الرجوع، سحبة iOS، أو `pop` بعد الحذف).
sealed class ClientChange extends Equatable {
  final int id;

  const ClientChange(this.id);

  @override
  List<Object?> get props => [id];
}

/// اتضاف عميل جديد.
class ClientCreated extends ClientChange {
  final ClientDetails client;

  ClientCreated(this.client) : super(client.id);

  @override
  List<Object?> get props => [id, client];
}

/// اتعدّلت بيانات عميل.
class ClientUpdated extends ClientChange {
  final ClientDetails client;

  ClientUpdated(this.client) : super(client.id);

  @override
  List<Object?> get props => [id, client];
}

/// اتغيّرت حالة التفعيل.
class ClientActiveToggled extends ClientChange {
  final bool isActive;

  const ClientActiveToggled(super.id, {required this.isActive});

  @override
  List<Object?> get props => [id, isActive];
}

/// اتحذف عميل.
class ClientDeleted extends ClientChange {
  const ClientDeleted(super.id);
}

/// قناة بث التغييرات بين شاشات موديول العملاء.
///
/// بتتسجّل `registerLazySingleton`. الـ blocs اللي بتعمل تغيير بتنادي
/// [notify]، والـ blocs اللي محتاجة تتحدّث بتسمع لـ [changes].
class ClientsChangeNotifier {
  final StreamController<ClientChange> _controller =
      StreamController<ClientChange>.broadcast();

  Stream<ClientChange> get changes => _controller.stream;

  void notify(ClientChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
