import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// بيانات العميل الكاملة.
///
/// نفس الشكل بيرجع في:
/// - `client` جوه `GET /clients/{id}`.
/// - `CreatedClientDto` بعد الإضافة (`POST`) والتعديل (`PUT`).
///
/// كل الحقول ممكن تكون `null` ما عدا: `id`, `fullName`, `address`,
/// `phoneNumber`, `isActive`, `createdAt`.
class ClientDetails extends Equatable {
  final int id;
  final String fullName;
  final String address;
  final String phoneNumber;
  final bool isActive;
  final DateTime? createdAt;

  final String? email;
  final String? nationalId;
  final String? whatsappNumber;
  final String? clientCode;
  final String? region;
  final String? occupation;
  final String? building;
  final String? floor;
  final String? department;
  final String? imageUrl;

  const ClientDetails({
    required this.id,
    required this.fullName,
    this.address = '',
    this.phoneNumber = '',
    this.isActive = true,
    this.createdAt,
    this.email,
    this.nationalId,
    this.whatsappNumber,
    this.clientCode,
    this.region,
    this.occupation,
    this.building,
    this.floor,
    this.department,
    this.imageUrl,
  });

  factory ClientDetails.fromJson(Map<String, dynamic> json) => ClientDetails(
        id: _toInt(json['id']) ?? 0,
        fullName: json['fullName']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        phoneNumber: json['phoneNumber']?.toString() ?? '',
        isActive: json['isActive'] as bool? ?? true,
        createdAt: AppFormat.parseDate(json['createdAt']),
        email: _nullIfEmpty(json['email']),
        nationalId: _nullIfEmpty(json['nationalId']),
        whatsappNumber: _nullIfEmpty(json['whatsappNumber']),
        clientCode: _nullIfEmpty(json['clientCode']),
        region: _nullIfEmpty(json['region']),
        occupation: _nullIfEmpty(json['occupation']),
        building: _nullIfEmpty(json['building']),
        floor: _nullIfEmpty(json['floor']),
        department: _nullIfEmpty(json['department']),
        imageUrl: _nullIfEmpty(json['imageUrl']),
      );

  /// الرقم اللي بيتفتح عليه الواتساب: رقم الواتساب لو موجود، وإلا التليفون.
  String get whatsappOrPhone => whatsappNumber ?? phoneNumber;

  /// العنوان التفصيلي:
  /// "{address} - {region} - عمارة {building} - دور {floor} - شقة {department}".
  ///
  /// أي جزء قيمته `null` بيتشال. الكلمات الثابتة جاية من الترجمة عشان
  /// الموديل ميبقاش فيه نص عربي inline.
  String detailedAddress({
    required String buildingLabel,
    required String floorLabel,
    required String departmentLabel,
  }) {
    final parts = <String>[
      if (address.trim().isNotEmpty) address.trim(),
      ?region,
      if (building != null) '$buildingLabel $building',
      if (floor != null) '$floorLabel $floor',
      if (department != null) '$departmentLabel $department',
    ];
    return parts.join(' - ');
  }

  ClientDetails copyWith({bool? isActive}) => ClientDetails(
        id: id,
        fullName: fullName,
        address: address,
        phoneNumber: phoneNumber,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
        email: email,
        nationalId: nationalId,
        whatsappNumber: whatsappNumber,
        clientCode: clientCode,
        region: region,
        occupation: occupation,
        building: building,
        floor: floor,
        department: department,
        imageUrl: imageUrl,
      );

  @override
  List<Object?> get props => [
        id,
        fullName,
        address,
        phoneNumber,
        isActive,
        createdAt,
        email,
        nationalId,
        whatsappNumber,
        clientCode,
        region,
        occupation,
        building,
        floor,
        department,
        imageUrl,
      ];
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

String? _nullIfEmpty(dynamic v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}
