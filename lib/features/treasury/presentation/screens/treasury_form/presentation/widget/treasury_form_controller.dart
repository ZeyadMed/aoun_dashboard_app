import 'package:flutter/material.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/treasury_model.dart';

/// حالة فورم الخزنة: الاسم والرصيد الافتتاحي، والنوع والمندوب والـ switches.
/// [ChangeNotifier] عشان الاختيارات تعيد بناء الأجزاء اللي بتعرضها بس.
class TreasuryFormController extends ChangeNotifier {
  TreasuryFormController({Treasury? initial})
    : name = TextEditingController(text: initial?.name ?? ''),
      initialBalance = TextEditingController(),
      _type = TreasuryType.selectable.contains(initial?.type)
          ? initial!.type
          : TreasuryType.main,
      _representativeId = initial?.representativeId,
      _isActive = initial?.isActive ?? true,
      _shared = initial?.sharedWithAllRepresentatives ?? false;

  final TextEditingController name;

  /// في الإضافة بس — فاضي = 0.
  final TextEditingController initialBalance;

  TreasuryType _type;
  int? _representativeId;
  bool _isActive;
  bool _shared;

  TreasuryType get type => _type;
  int? get representativeId => _representativeId;
  bool get isActive => _isActive;
  bool get shared => _shared;

  /// المندوب بيظهر بس مع خزنة المندوب.
  bool get showsRepresentative => _type == TreasuryType.subRepresentative;

  set type(TreasuryType value) {
    _type = value;
    notifyListeners();
  }

  set representativeId(int? value) {
    _representativeId = value;
    notifyListeners();
  }

  set isActive(bool value) {
    _isActive = value;
    notifyListeners();
  }

  set shared(bool value) {
    _shared = value;
    notifyListeners();
  }

  /// `representativeId` بيتبعت `null` لو النوع مش "مندوب" (في `toJson`).
  TreasuryFormRequest toRequest() => TreasuryFormRequest(
    name: name.text.trim(),
    type: _type,
    initialBalance: AppFormat.parseNumber(initialBalance.text) ?? 0,
    isActive: _isActive,
    representativeId: showsRepresentative ? _representativeId : null,
    sharedWithAllRepresentatives: _shared,
  );

  @override
  void dispose() {
    name.dispose();
    initialBalance.dispose();
    super.dispose();
  }
}
