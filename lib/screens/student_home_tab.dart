import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'announcements_screen.dart';
import 'attendance_screen.dart';
import 'competitions_screen.dart';
import 'results_screen.dart';
import 'teachers_screen.dart';
import 'top10_screen.dart';

class _Tile {
  const _Tile(this.so, this.en, this.icon, this.color, this.page);
  final String so;
  final String en;
  final IconData icon;
  final Color color;
  final Widget page;
}

class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({super.key, required this.profile});

  final UserProfile profile;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    const tiles = <_Tile>[
      _Tile('Xaadirin', 'Attendance', Icons.event_available, Color(0xFF0E8A2B),
          AttendanceScreen()),
      _Tile('Natiijo Imtixaan', 'Exam Results', Icons.description,
          Color(0xFF1565C0), ResultsScreen()),
      _Tile('Ogeysiisyo', 'Announcements', Icons.campaign, Color(0xFF7B3FC4),
          AnnouncementsScreen()),
      _Tile('Tartamo', 'Competitions', Icons.emoji_events, Color(0xFFE0A100),
          CompetitionsScreen()),
      _Tile('Macallimiin', 'Teachers', Icons.groups, Color(0xFF1E88E5),
          TeachersScreen()),
      _Tile('Top 10', 'Best Students', Icons.workspace_premium,
          Color(0xFFD98200), Top10Screen()),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
      color: AppColors.darkGreen,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
              child: Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/icon/logo.png',
                      width: 48,
                      height: 48,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kaahiye',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'Primary & Secondary School',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _open(context, const AnnouncementsScreen()),
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F7F6),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _studentCard(),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.92,
                      children: [
                        for (final t in tiles) _tile(context, t),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _banner(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _studentCard() {
    final cls = profile.className;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4E9E6)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: const Color(0xFFE6F6E8),
            child: Text(
              initials(profile.fullName),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  cls == null ? 'Arday' : 'Arday • $cls',
                  style: const TextStyle(fontSize: 15, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                const StatusChip(
                  text: '✓ Active',
                  color: AppColors.green,
                  bg: Color(0xFFE6F6E8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, _Tile t) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(context, t.page),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE4E9E6)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(t.icon, size: 36, color: t.color),
              const SizedBox(height: 8),
              Text(
                t.so,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                t.en,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner(BuildContext context) {
    return Material(
      color: const Color(0xFFE8F1FB),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(context, const CompetitionsScreen()),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Natiijada Tartamada',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ka daawo guuleystayaasha tartamada dugsiga.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.emoji_events, size: 56, color: Color(0xFFE0A100)),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
