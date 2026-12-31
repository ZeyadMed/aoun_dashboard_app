import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../../../../models/client_details_model.dart';
import '../../data/client_form_model_request.dart';

/// كل الـ controllers بتاعة الفورم في مكان واحد: الملء، بناء الطلب، والـ dispose.
class ClientFormControllers {
  final fullName = TextEditingController();
  final phoneNumber = TextEditingController();
  final address = TextEditingController();
  final password = TextEditingController();
  final email = TextEditingController();
  final nationalId = TextEditingController();
  final whatsappNumber = TextEditingController();
  final clientCode = TextEditingController();
  final region = TextEditingController();
  final occupation = TextEditingController();
  final building = TextEditingController();
  final floor = TextEditingController();
  final department = TextEditingController();

  /// الأرقام المحفوظة في التعديل — `null` في الإضافة.
  String? originalPhone;
  String? originalWhatsapp;

  List<TextEditingController> get _all => [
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
      ];

  /// بيملى الفورم بكل القيم الحالية — لازم في التعديل، لأن أي حقل
  /// اختياري مش متبعت بيتمسح على السيرفر.
  void fill(ClientDetails client) {
    originalPhone = client.phoneNumber;
    originalWhatsapp = client.whatsappNumber;
    fullName.text = client.fullName;
    phoneNumber.text = client.phoneNumber;
    address.text = client.address;
    email.text = client.email ?? '';
    nationalId.text = client.nationalId ?? '';
    whatsappNumber.text = client.whatsappNumber ?? '';
    clientCode.text = client.clientCode ?? '';
    region.text = client.region ?? '';
    occupation.text = client.occupation ?? '';
    building.text = client.building ?? '';
    floor.text = client.floor ?? '';
    department.text = client.department ?? '';
  }

  ClientFormRequest toRequest({required bool isEdit, File? image}) =>
      ClientFormRequest(
        fullName: fullName.text,
        phoneNumber: phoneNumber.text,
        address: address.text,
        password: isEdit ? null : password.text,
        email: email.text,
        nationalId: nationalId.text,
        whatsappNumber: whatsappNumber.text,
        clientCode: clientCode.text,
        region: region.text,
        occupation: occupation.text,
        building: building.text,
        floor: floor.text,
        department: department.text,
        image: image,
      );

  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
  }
}
