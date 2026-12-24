import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/shareholder_model.dart';

/// حالة فورم المساهم. نسبة الشركة بتتغير من الـ Slider أو الحقل، والاتنين
/// بيفضلوا متزامنين.
class ShareholderFormController extends ChangeNotifier {
  ShareholderFormController({Shareholder? initial})
    : name = TextEditingController(text: initial?.name ?? ''),
      phone = TextEditingController(text: initial?.phoneNumber ?? ''),
      address = TextEditingController(text: initial?.address ?? ''),
      notes = TextEditingController(text: initial?.notes ?? ''),
      amount = TextEditingController(
        text: initial == null
            ? ''
            : AppFormat.editable(initial.contributedAmount),
      ),
      percentage = TextEditingController(
        text: AppFormat.editable(
          initial?.companyPercentage ?? defaultPercentage,
        ),
      ),
      _percentage = (initial?.companyPercentage ?? defaultPercentage)
          .toDouble(),
      _treasuryId = initial?.capitalTreasuryId;

  /// نسبة الشركة الافتراضية لمساهم جديد (زي الداشبورد).
  static const double defaultPercentage = 20;

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController address;
  final TextEditingController notes;

  /// في الإضافة بس.
  final TextEditingController amount;
  final TextEditingController percentage;

  double _percentage;
  int? _treasuryId;

  double get companyPercentage => _percentage;
  int? get treasuryId => _treasuryId;

  set treasuryId(int? value) {
    _treasuryId = value;
    notifyListeners();
  }

  /// من الـ Slider: بيحدّث الحقل كمان.
  void setPercentage(double value) {
    _percentage = AppFormat.round2(value.clamp(0, 100));
    percentage.text = AppFormat.editable(_percentage);
    notifyListeners();
  }

  /// من الحقل: الـ Slider بيتبعه لو الرقم صحيح.
  void onPercentageTyped(String text) {
    final value = AppFormat.parseNumber(text);
    if (value == null || value < 0 || value > 100) return;
    _percentage = value.toDouble();
    notifyListeners();
  }

  num get contributedAmount => AppFormat.parseNumber(amount.text) ?? 0;

  ShareholderFormRequest toRequest() => ShareholderFormRequest(
    name: name.text,
    phoneNumber: phone.text,
    address: address.text,
    notes: notes.text,
    companyPercentage: _percentage,
    contributedAmount: contributedAmount,
    capitalTreasuryId: _treasuryId,
  );

  @override
  void dispose() {
    for (final c in [name, phone, address, notes, amount, percentage]) {
      c.dispose();
    }
    super.dispose();
  }
}
