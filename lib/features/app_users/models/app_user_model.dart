import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import '../../../core/permissions/permissions.dart';

/// حساب دخول للداشبورد. كل حساب ليه دور واحد، و`userName` دايماً نفس
/// الإيميل.
class AppUser extends Equatable {
  /// GUID مش رقم.
  final String id;
  final String email;
  final String? phoneNumber;

  /// `id` الدور (`Admin`، `Accountant`...)، وممكن يبقى `null`.
  final String? role;

  const AppUser({
    required this.id,
    this.email = '',
    this.phoneNumber,
    this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: AppJson.string(json['id']) ?? '',
        email: AppJson.string(json['email']) ??
            AppJson.string(json['userName']) ??
            '',
        phoneNumber: AppJson.string(json['phoneNumber']),
        role: AppJson.string(json['role']),
      );

  /// المستخدم ده حساب مندوب — بيتعدّل ويتحذف من شاشة المناديب.
  bool get isRepresentative => role == AppRoles.representative;

  @override
  List<Object?> get props => [id, email, phoneNumber, role];
}

/// دور: اعرض [nameAr] وابعت [id].
class AppRole extends Equatable {
  final String id;
  final String nameAr;

  const AppRole({required this.id, required this.nameAr});

  factory AppRole.fromJson(Map<String, dynamic> json) {
    final id = AppJson.string(json['id']) ?? '';
    return AppRole(id: id, nameAr: AppJson.string(json['nameAr']) ?? id);
  }

  bool get isRepresentative => id == AppRoles.representative;

  @override
  List<Object?> get props => [id, nameAr];
}

/// Body إضافة مستخدم أو تعديله.
class AppUserFormRequest extends Equatable {
  final String email;
  final String phoneNumber;

  /// مطلوب في الإضافة، واختياري في التعديل.
  final String password;
  final String role;

  const AppUserFormRequest({
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        if (password.isNotEmpty) 'password': password,
        'role': role,
      };

  @override
  List<Object?> get props => [email, phoneNumber, password, role];
}

/// بيتبعت لما مستخدم يتضاف أو يتعدّل أو يتحذف — ليستة المستخدمين بتسمع.
class AppUsersChangeNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get changes => _controller.stream;

  void notify() {
    if (!_controller.isClosed) _controller.add(null);
  }

  Future<void> dispose() => _controller.close();
}
