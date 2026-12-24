import 'package:equatable/equatable.dart';

class LoginEvent extends Equatable {
  final String email;
  final String password;

  /// "تذكرني": لو `false` الجلسة مش بتتحفظ بعد قفل التطبيق.
  final bool rememberMe;

  const LoginEvent({
    required this.email,
    required this.password,
    this.rememberMe = true,
  });

  @override
  List<Object?> get props => [email, password, rememberMe];
}
