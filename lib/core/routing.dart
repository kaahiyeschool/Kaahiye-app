import 'package:flutter/material.dart';

import '../screens/public_home_screen.dart';
import '../screens/staff_home_screen.dart';
import '../screens/staff_placeholder_screen.dart';
import '../screens/student_shell.dart';
import '../screens/welcome_screen.dart';
import 'models.dart';
import 'roles.dart';
import 'supabase_service.dart';

Widget homeFor(UserProfile p) {
  switch (p.role) {
    case UserRole.student:
      return StudentShell(profile: p);
    case UserRole.public:
      return const PublicHomeScreen();
    case UserRole.admin:
    case UserRole.teacher:
      return StaffHomeScreen(profile: p);
    default:
      return StaffPlaceholderScreen(profile: p);
  }
}

Future<void> logout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Ka bax?'),
      content: const Text('Ma hubtaa inaad ka baxayso akoonka?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text('Maya'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(c).pop(true),
          child: const Text('Haa, ka bax'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await AuthService.signOut();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
    (route) => false,
  );
}
