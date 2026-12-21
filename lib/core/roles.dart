import 'package:flutter/material.dart';

enum UserRole { student, teacher, accountant, admin, parent, public }

class RoleInfo {
  const RoleInfo({
    required this.role,
    required this.so,
    required this.en,
    required this.icon,
    required this.bg,
    required this.border,
    required this.fg,
  });

  final UserRole role;
  final String so;
  final String en;
  final IconData icon;
  final Color bg;
  final Color border;
  final Color fg;
}

const List<RoleInfo> kRoles = [
  RoleInfo(
    role: UserRole.student,
    so: 'Arday',
    en: 'Student',
    icon: Icons.school,
    bg: Color(0xFFE6F6E8),
    border: Color(0xFFC3E6C8),
    fg: Color(0xFF0E8A2B),
  ),
  RoleInfo(
    role: UserRole.teacher,
    so: 'Macallin',
    en: 'Teacher',
    icon: Icons.cast_for_education,
    bg: Color(0xFFE5F0FD),
    border: Color(0xFFC4DBF6),
    fg: Color(0xFF1565C0),
  ),
  RoleInfo(
    role: UserRole.accountant,
    so: 'Xisaabiye',
    en: 'Accountant',
    icon: Icons.calculate,
    bg: Color(0xFFFFF4DC),
    border: Color(0xFFF3DFB0),
    fg: Color(0xFF9A5B0F),
  ),
  RoleInfo(
    role: UserRole.admin,
    so: 'Maamule',
    en: 'Administrator',
    icon: Icons.shield,
    bg: Color(0xFFEFE8FB),
    border: Color(0xFFD9CCF3),
    fg: Color(0xFF5B3CA8),
  ),
  RoleInfo(
    role: UserRole.parent,
    so: 'Waalid',
    en: 'Parent',
    icon: Icons.family_restroom,
    bg: Color(0xFFFCE7E7),
    border: Color(0xFFF3C7C7),
    fg: Color(0xFFD64545),
  ),
  RoleInfo(
    role: UserRole.public,
    so: 'Dadweyne',
    en: 'Public',
    icon: Icons.public,
    bg: Color(0xFFE3F1FD),
    border: Color(0xFFC3DEF6),
    fg: Color(0xFF0A5BB5),
  ),
];

RoleInfo infoFor(UserRole r) => kRoles.firstWhere((x) => x.role == r);
