import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/roles.dart';
import '../core/routing.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Macallin / Xisaabiye / Maamule / Waalid: dashboard-kooda Phase 3.
class StaffPlaceholderScreen extends StatelessWidget {
  const StaffPlaceholderScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final info = infoFor(profile.role);
    return Scaffold(
      appBar: kAppBar('Kaahiye'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(info.icon, size: 72, color: info.fg),
              const SizedBox(height: 16),
              Text(
                'Ku soo dhawaaw, ${profile.fullName}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Dashboard-ka ${info.so} wuxuu imanayaa Phase 3.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Ka bax (Logout)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
