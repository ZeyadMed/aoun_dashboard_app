abstract interface class Failure {
  final String message;

  Failure(this.message);
}

class AuthFailure extends Failure {
  AuthFailure({required String message}) : super(message);
}

class ValidationFailure extends Failure {
  final List<String> errors;

  /// كود الـ HTTP لو الشاشة محتاجة تفرّق (409 = تعارض بيانات زي موبايل
  /// مكرر، فالرسالة بتظهر تحت الحقل نفسه). `null` = مش معروف.
  final int? statusCode;

  ValidationFailure({
    required String message,
    required this.errors,
    this.statusCode,
  }) : super(message);

  bool get isConflict => statusCode == 409;
}

class ConnectionFailure extends Failure {
  ConnectionFailure({required String message}) : super(message);
}

class CacheFailure extends Failure {
  CacheFailure({required String message}) : super(message);
}

class RequestTimeOutFailure extends Failure {
  RequestTimeOutFailure({required String message}) : super(message);
}

class SendTimeOutFailure extends Failure {
  SendTimeOutFailure({required String message}) : super(message);
}

class UnknownFailure extends Failure {
  UnknownFailure({required String message}) : super(message);
}

class ParsingFailure extends Failure {
  ParsingFailure({required String message}) : super(message);
  @override toString(){
    return message;
  }
}

class ServerFailure extends Failure {
  ServerFailure({required String message}) : super(message);
}

class UnauthorizedFailure extends Failure {
  UnauthorizedFailure({required String message}) : super(message);
}

class NetworkFailure extends Failure {
  NetworkFailure({required String message}) : super(message);
}

class PaymentFailure extends Failure {
  PaymentFailure({required String message}) : super(message);
}

class VerifyOTPFailure extends Failure {
  VerifyOTPFailure({required String message}) : super(message);
}

class BanFailure extends Failure {
  BanFailure({required String message}) : super(message);
}

class SyncAppFailure extends Failure {
  SyncAppFailure({required String message}) : super(message);
}

/// 403: المستخدم معندوش صلاحية على الـ endpoint ده (الـ body بيرجع فاضي).
///
/// الشاشات بتستخدمه عشان تخفي القسم أو تعرض "ليس لديك صلاحية" بدل رسالة
/// خطأ عامة.
class ForbiddenFailure extends Failure {
  ForbiddenFailure({required String message}) : super(message);
}

class NotFoundFailure extends Failure {
  NotFoundFailure({required String message}) : super(message);
}
class GoogleMapsFailure extends Failure {
  GoogleMapsFailure({required String message}) : super(message);
}