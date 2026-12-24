import 'package:equatable/equatable.dart';

/// الدخول بحساب مندوب.
class StartImpersonationEvent extends Equatable {
  /// GUID حساب الدخول (`appUser.id`).
  final String userId;

  /// اسم المندوب للشريط الثابت ("أنت داخل بحساب محمد علي").
  final String displayName;

  const StartImpersonationEvent({
    required this.userId,
    required this.displayName,
  });

  @override
  List<Object?> get props => [userId, displayName];
}
