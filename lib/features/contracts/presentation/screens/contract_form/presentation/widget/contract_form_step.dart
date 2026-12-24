import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// خطوات فورم العقد (من المخزن). العقد المباشر ليه شاشة لوحده
/// (`DirectContractScreen`).
enum ContractFormStep {
  client('contracts.step.client', Icons.person_outline),
  items('contracts.step.items', Icons.inventory_2_outlined),
  payment('contracts.step.payment', Icons.payments_outlined),
  review('contracts.step.review', Icons.fact_check_outlined);

  const ContractFormStep(this._key, this.icon);

  final String _key;
  final IconData icon;

  String get title => _key.tr();
}
