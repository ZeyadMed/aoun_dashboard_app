import 'package:flutter/material.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../models/voucher_model.dart';

/// حالة فورم السند: النوع والمبلغ والخزنة والطرف والتصنيف والتاريخ
/// والملاحظات. [voucher] = السند اللي بيتعدّل، و`null` في السند الجديد.
class VoucherFormController extends ChangeNotifier {
  VoucherFormController({this.voucher})
    : amount = TextEditingController(text: AppFormat.editable(voucher?.amount)),
      notes = TextEditingController(text: voucher?.notes ?? ''),
      _treasuryId = (voucher?.treasuryId ?? 0) > 0 ? voucher!.treasuryId : null,
      _date = voucher?.date ?? DateTime.now(),
      _partyType = _initialPartyType(voucher),
      _partyId = voucher?.editablePartyId,
      _partyName = voucher?.partyName;

  static TreasuryPartyType _initialPartyType(Voucher? voucher) {
    final type = voucher?.editablePartyType ?? TreasuryPartyType.other;
    return type == TreasuryPartyType.unknown ? TreasuryPartyType.other : type;
  }

  final Voucher? voucher;
  final TextEditingController amount;
  final TextEditingController notes;

  VoucherType _type = VoucherType.receipt;
  int? _treasuryId;
  DateTime _date;
  TreasuryPartyType _partyType;
  int? _partyId;
  String? _partyName;
  int? _classificationId;

  bool get isEdit => voucher != null;

  /// الطرف بيتعدّل في السند الجديد واليدوي بس.
  bool get canEditParty => voucher?.isManual ?? true;

  VoucherType get type => _type;
  int? get treasuryId => _treasuryId;
  DateTime get date => _date;
  TreasuryPartyType get partyType => _partyType;
  int? get partyId => _partyId;
  String? get partyName => _partyName;
  int? get classificationId => _classificationId;

  num get amountValue => AppFormat.parseNumber(amount.text) ?? 0;

  /// الطرف مطلوب لكل الأنواع اللي ليها بحث.
  bool get partyRequired => _partyType.isSearchable;

  /// الفلوس هتخرج من الخزنة؟ مع الحساب الفرعي المعنى معكوس: `Receipt` =
  /// صرف للحساب الفرعي. في التعديل حسب نوع السند الفعلي.
  bool get isOutflow {
    final v = voucher;
    if (v != null) return v.type == VoucherType.payment;
    return _partyType == TreasuryPartyType.subAccount
        ? _type == VoucherType.receipt
        : _type == VoucherType.payment;
  }

  num get outgoing => isOutflow ? amountValue : 0;

  /// في التعديل: مبلغ سند الصرف القديم بيرجع لخزنته قبل حساب التحذير.
  (int, num)? get refund {
    final v = voucher;
    if (v == null || v.type != VoucherType.payment) return null;
    return (v.treasuryId, v.amount);
  }

  /// أنواع الأطراف المتاحة. في تعديل السند اليدوي من غير حساب فرعي
  /// ومساهم (النوع والتصنيف مبيتعدّلوش)، إلا لو هو النوع الحالي.
  List<TreasuryPartyType> partyTypes(PermissionsService permissions) {
    final types = permissions.voucherPartyTypes
        .where(
          (t) =>
              !isEdit ||
              (t != TreasuryPartyType.subAccount &&
                  t != TreasuryPartyType.shareholder),
        )
        .toList();
    if (!types.contains(_partyType)) types.add(_partyType);
    return types;
  }

  set type(VoucherType value) {
    _type = value;
    notifyListeners();
  }

  set treasuryId(int? value) {
    _treasuryId = value;
    notifyListeners();
  }

  set date(DateTime value) {
    _date = value;
    notifyListeners();
  }

  set classificationId(int? value) {
    _classificationId = value;
    notifyListeners();
  }

  /// بيفضّي الطرف والتصنيف.
  void setPartyType(TreasuryPartyType value) {
    if (value == _partyType) return;
    _partyType = value;
    _partyId = null;
    _partyName = null;
    _classificationId = null;
    notifyListeners();
  }

  void setParty(VoucherParty? party) {
    _partyId = party?.id;
    _partyName = party?.name;
    notifyListeners();
  }

  /// الـ Chips السريعة بتزوّد على المبلغ الحالي.
  void addAmount(num value) {
    amount.text = AppFormat.editable(AppFormat.round2(amountValue + value));
    notifyListeners();
  }

  void amountChanged() => notifyListeners();

  VoucherCreateRequest toCreateRequest() => VoucherCreateRequest(
    type: _type,
    amount: amountValue,
    treasuryId: _treasuryId!,
    date: _date,
    partyType: _partyType,
    partyId: _partyId,
    notes: notes.text,
    capitalClassificationId: _classificationId,
  );

  /// الطرف والملاحظات بيتبعتوا دايماً بقيمتهم الحالية — من غيرهم السيرفر
  /// بيمسحهم.
  VoucherUpdateRequest toUpdateRequest() => VoucherUpdateRequest(
    amount: amountValue,
    treasuryId: _treasuryId!,
    date: _date,
    partyType: _partyType,
    partyId: _partyType == TreasuryPartyType.other && canEditParty
        ? null
        : _partyId,
    notes: notes.text,
  );

  @override
  void dispose() {
    amount.dispose();
    notes.dispose();
    super.dispose();
  }
}
