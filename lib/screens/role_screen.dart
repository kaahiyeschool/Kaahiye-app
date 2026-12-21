import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/backdrop.dart';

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

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  UserRole? _selected;

  void _continue() {
    final info = kRoles.firstWhere((r) => r.role == _selected);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RolePlaceholderScreen(info: info)),
    );
  }

  Widget _card(RoleInfo info) {
    final selected = _selected == info.role;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _selected = info.role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: info.bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.blue : info.border,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(info.icon, size: 46, color: info.fg),
                    const SizedBox(height: 10),
                    Text(
                      info.so,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      info.en,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.blue,
                    size: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Backdrop(style: BackdropStyle.roles),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Dooro Nooca Akoonka',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ka dooro doorkaaga app-ka Kaahiye',
                  style: TextStyle(fontSize: 16, color: AppColors.muted),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.05,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    children: kRoles.map(_card).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _selected == null ? null : _continue,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Sii Soco',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Meel-ku-meel ah: Phase 2 waxaa laga dhisi doonaa Login + Dashboard.
class RolePlaceholderScreen extends StatelessWidget {
  const RolePlaceholderScreen({super.key, required this.info});

  final RoleInfo info;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(info.so)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(info.icon, size: 72, color: info.fg),
              const SizedBox(height: 16),
              Text(
                'Gelitaanka ${info.so} (${info.en})',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Login iyo Dashboard waxay imanayaan Phase 2.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
