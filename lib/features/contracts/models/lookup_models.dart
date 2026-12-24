import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';

/// أي عنصر في قايمة منسدلة: رقم واسم.
abstract interface class Lookup {
  int get id;
  String get name;
}

/// منتج، مخزن، مندوب، أو مورد: `{ "id": 7, "name": "..." }`.
class LookupItem extends Equatable implements Lookup {
  @override
  final int id;
  @override
  final String name;

  /// `warehouses/lookup` بيرجع المخازن الموقوفة ومن غير `isActive`، فالقيمة
  /// دي بتتحدد من `GET warehouses` (شوف `ContractLookupsDataSource`)، و
  /// `LookupPickerSheet` بيخفي الموقوف من الاختيارات.
  final bool isActive;

  const LookupItem({required this.id, required this.name, this.isActive = true});

  factory LookupItem.fromJson(Map<String, dynamic> json) => LookupItem(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['name']) ?? '',
      );

  LookupItem copyWith({bool? isActive}) =>
      LookupItem(id: id, name: name, isActive: isActive ?? this.isActive);

  @override
  List<Object?> get props => [id, name, isActive];
}

/// خزنة. ليستة السيرفر من غير خزن الأرباح، والمندوب بيشوف خزنه هو
/// والخزن المشتركة مع كل المناديب.
class TreasuryLookup extends Equatable implements Lookup {
  @override
  final int id;
  @override
  final String name;
  final TreasuryType type;
  final bool sharedWithAllRepresentatives;
  final int? representativeId;

  /// `false` بس لو السيرفر قال كده صراحةً — أي قيمة تانية (أو مفيش) = `true`.
  final bool allowsManualOperations;

  /// الرصيد الحالي لو السيرفر رجّعه (`currentBalance` أو `balance`)،
  /// و`null` لو مش موجود.
  final num? balance;

  const TreasuryLookup({
    required this.id,
    required this.name,
    this.type = TreasuryType.unknown,
    this.sharedWithAllRepresentatives = false,
    this.representativeId,
    this.allowsManualOperations = true,
    this.balance,
  });

  factory TreasuryLookup.fromJson(Map<String, dynamic> json) => TreasuryLookup(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['name']) ?? '',
        type: TreasuryType.fromApi(json['type']),
        sharedWithAllRepresentatives:
            json['sharedWithAllRepresentatives'] == true,
        representativeId: AppJson.toInt(json['representativeId']),
        allowsManualOperations: json['allowsManualOperations'] != false,
        balance: AppJson.toNum(json['currentBalance'] ?? json['balance']),
      );

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        sharedWithAllRepresentatives,
        representativeId,
        allowsManualOperations,
        balance,
      ];
}

/// كل الـ lookups اللي فورم العقد محتاجها.
class ContractLookups extends Equatable {
  final List<LookupItem> products;
  final List<LookupItem> warehouses;
  final List<TreasuryLookup> treasuries;

  /// أول عنصر "الإدارة" (id = 0) للأدمن.
  final List<LookupItem> representatives;
  final List<LookupItem> suppliers;

  const ContractLookups({
    this.products = const [],
    this.warehouses = const [],
    this.treasuries = const [],
    this.representatives = const [],
    this.suppliers = const [],
  });

  /// القايمة الخاصة بنوع معيّن.
  List<Lookup> of(LookupType type) => switch (type) {
        LookupType.products => products,
        LookupType.warehouses => warehouses,
        LookupType.treasuries => treasuries,
        LookupType.representatives => representatives,
        LookupType.suppliers => suppliers,
      };

  /// اسم العنصر برقمه، و`null` لو مش موجود (القايمة لسه متحمّلتش مثلاً).
  String? nameOf(LookupType type, int? id) {
    if (id == null) return null;
    for (final item in of(type)) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  ContractLookups copyWith({
    List<LookupItem>? products,
    List<LookupItem>? warehouses,
    List<TreasuryLookup>? treasuries,
    List<LookupItem>? representatives,
    List<LookupItem>? suppliers,
  }) =>
      ContractLookups(
        products: products ?? this.products,
        warehouses: warehouses ?? this.warehouses,
        treasuries: treasuries ?? this.treasuries,
        representatives: representatives ?? this.representatives,
        suppliers: suppliers ?? this.suppliers,
      );

  @override
  List<Object?> get props =>
      [products, warehouses, treasuries, representatives, suppliers];
}

/// أنواع الـ lookups — كل شاشة بتطلب اللي محتاجاه بس.
enum LookupType { products, warehouses, treasuries, representatives, suppliers }
