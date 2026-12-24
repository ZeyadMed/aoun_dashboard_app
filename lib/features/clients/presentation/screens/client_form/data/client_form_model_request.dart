import 'dart:io';

import 'package:equatable/equatable.dart';

/// بيانات فورم إضافة/تعديل عميل — بتتبعت `multipart/form-data`.
class ClientFormRequest extends Equatable {
  // ─── مطلوب ─────────────────────────────────────────────────
  final String fullName;
  final String phoneNumber;
  final String address;

  /// مطلوبة في الإضافة بس (كلمة دخول تطبيق العملاء). مش بتتبعت في التعديل.
  final String? password;

  // ─── اختياري ───────────────────────────────────────────────
  final String? email;
  final String? nationalId;
  final String? whatsappNumber;
  final String? clientCode;
  final String? region;
  final String? occupation;
  final String? building;
  final String? floor;
  final String? department;

  /// صورة جديدة. في التعديل: `null` = الصورة القديمة تفضل زي ما هي.
  final File? image;

  const ClientFormRequest({
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    this.password,
    this.email,
    this.nationalId,
    this.whatsappNumber,
    this.clientCode,
    this.region,
    this.occupation,
    this.building,
    this.floor,
    this.department,
    this.image,
  });

  /// الحقول النصية للـ FormData.
  ///
  /// ⚠️ في التعديل أي حقل اختياري مش متبعت بيتمسح على السيرفر، فالفورم
  /// لازم يتملي بكل القيم الحالية الأول (وده اللي بيحصل). الحقل اللي
  /// المستخدم فضّاه بيتشال من الطلب عن قصد → بيتمسح، وده المطلوب.
  /// مش بنبعت `""` عشان الإيميل والرقم القومي عليهم شرط "مش مستخدم قبل
  /// كده"، والنص الفاضي ممكن يتحسب مكرر بين العملاء.
  Map<String, dynamic> toFields({required bool includePassword}) => {
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'address': address.trim(),
        if (includePassword && password != null) 'password': password,
        ..._nonEmpty({
          'email': email,
          'nationalId': nationalId,
          'whatsappNumber': whatsappNumber,
          'clientCode': clientCode,
          'region': region,
          'occupation': occupation,
          'building': building,
          'floor': floor,
          'department': department,
        }),
      };

  static Map<String, String> _nonEmpty(Map<String, String?> fields) => {
        for (final entry in fields.entries)
          if (entry.value != null && entry.value!.trim().isNotEmpty)
            entry.key: entry.value!.trim(),
      };

  @override
  List<Object?> get props => [
        fullName,
        phoneNumber,
        address,
        password,
        email,
        nationalId,
        whatsappNumber,
        clientCode,
        region,
        occupation,
        building,
        floor,
        department,
        image?.path,
      ];
}
