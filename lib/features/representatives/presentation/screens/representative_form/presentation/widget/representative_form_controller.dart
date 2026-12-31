import 'package:flutter/material.dart';

import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_model.dart';

/// حالة فورم المندوب: الحقول النصية والاختيارات (الصلاحيات، الحالة،
/// النسبة، التقييم). [ChangeNotifier] عشان الاختيارات تعيد بناء الأجزاء
/// اللي بتعرضها بس.
class RepresentativeFormController extends ChangeNotifier {
  RepresentativeFormController({Representative? initial, bool deactivate = false})
      : fullName = TextEditingController(text: initial?.fullName ?? ''),
        email = TextEditingController(text: initial?.email ?? ''),
        password = TextEditingController(),
        phoneNumber = TextEditingController(text: initial?.phoneNumber ?? ''),
        originalPhone = initial?.phoneNumber,
        _permissions =
            initial?.permissions ?? RepresentativePermission.salesAndCollection,
        _status = deactivate
            ? RepresentativeStatus.inactive
            : (initial?.status ?? RepresentativeStatus.active),
        _rate = (initial?.profitRatePercent ?? 0).toDouble().clamp(0, 100),
        _rating = initial?.performanceRating ?? 0;

  final TextEditingController fullName;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController phoneNumber;

  /// الرقم المحفوظ في التعديل.
  final String? originalPhone;

  RepresentativePermission _permissions;
  RepresentativeStatus _status;
  double _rate;
  int _rating;

  RepresentativePermission get permissions => _permissions;
  RepresentativeStatus get status => _status;

  /// نسبة العمولة 0..100.
  double get rate => _rate;

  /// 0..5.
  int get rating => _rating;

  set permissions(RepresentativePermission value) {
    _permissions = value;
    notifyListeners();
  }

  set status(RepresentativeStatus value) {
    _status = value;
    notifyListeners();
  }

  set rate(double value) {
    // خطوة نص في المية، ومن غير كسور طويلة.
    _rate = (value * 2).roundToDouble() / 2;
    notifyListeners();
  }

  set rating(int value) {
    _rating = value.clamp(0, 5);
    notifyListeners();
  }

  RepresentativeFormRequest toRequest() => RepresentativeFormRequest(
        fullName: fullName.text,
        email: email.text,
        password: password.text,
        phoneNumber: phoneNumber.text,
        permissions: _permissions,
        profitRatePercent: _rate,
        performanceRating: _rating,
        status: _status,
      );

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    phoneNumber.dispose();
    super.dispose();
  }
}
