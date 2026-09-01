import 'package:flutter/material.dart';

enum AccountStatus {
  active(
    value: 1,
    label: 'Activo',
    color: Colors.green,
    icon: Icons.check_circle,
  ),

  inactive(value: 2, label: 'Inactivo', color: Colors.grey, icon: Icons.cancel),

  suspended(
    value: 3,
    label: 'Suspendido',
    color: Colors.orange,
    icon: Icons.pause_circle,
  ),

  closed(value: 4, label: 'Cerrado', color: Colors.red, icon: Icons.block);

  final int value;
  final String label;
  final Color color;
  final IconData icon;

  const AccountStatus({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  static AccountStatus fromValue(int value) {
    return AccountStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => AccountStatus.inactive,
    );
  }
}
