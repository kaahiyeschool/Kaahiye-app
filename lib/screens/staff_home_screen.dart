import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/roles.dart';
import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'announcements_screen.dart';
import 'classes_screen.dart';
import 'competitions_screen.dart';
import 'enter_results_screen.dart';
import 'mark_attendance_screen.dart';
import 'profile_screen.dart';
import 'users_screen.dart';

class _T {
  const _T(this.so, this.en, this.icon, this.color, this.page);
  final String so;
  final String en;
  final IconData icon;
  final Color color;
  final Widget page;
}

/// Dashboard-ka Maamulaha iyo Macallinka.
class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key, required this.profile});

  final UserProfile profile;

  bool get _isAdmin => profile.role == UserRole.admin;

  Future<Map<String, int>> _stats() async {
    final profs = await db.from('profiles').select('role, is_active');
    final cls = await db.from('classes').select('id');
    var students = 0;
    var teachers = 0;
    for (final p in profs) {
      if (p['is_active'] != true) continue;
      if (p['role'] == 'student') students++;
      if (p['role'] == 'teacher') teachers++;
    }
    return {'students': students, 'teachers': teachers, 'classes': cls.length};
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final info = infoFor(profile.role);
    final tiles = <_T>[
      if (_isAdmin) ...[
        const _T('Ardayda', 'Students', Icons.school, Color(0xFF0E8A2B),
            UsersScreen(role: UserRole.student, canManage: true)),
        const _T('Macallimiin', 'Teachers', Icons.groups, Color(0xFF1E88E5),
            UsersScreen(role: UserRole.teacher, canManage: true)),
        const _T('Fasallada', 'Classes', Icons.class_outlined, Color(0xFF5B3CA8),
            ClassesScreen()),
      ] else
        const _T('Ardayda', 'Students', Icons.school, Color(0xFF0E8A2B),
            UsersScreen(role: UserRole.student, canManage: false)),
      const _T('Xaadirin', 'Attendance', Icons.event_available, Color(0xFF00897B),
          MarkAttendanceScreen()),
      const _T('Natiijo', 'Exam Results', Icons.description, Color(0xFF1565C0),
          EnterResultsScreen()),
      const _T('Ogeysiisyo', 'Announcements', Icons.campaign, Color(0xFF7B3FC4),
          AnnouncementsScreen(canPost: true)),
      if (_isAdmin)
        const _T('Tartamo', 'Competitions', Icons.emoji_events, Color(0xFFE0A100),
            CompetitionsScreen(canPost: true)),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.darkGreen,
        body: SafeArea(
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kaahiye',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            _isAdmin ? 'Dashboard-ka Maamulaha' : 'Dashboard-ka Macallinka',
                            style: const TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _open(context, ProfileScreen(profile: profile)),
                      icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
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
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE4E9E6)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: info.bg,
                              child: Text(
                                initials(profile.fullName),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: info.fg,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.fullName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${info.so} • ${info.en}',
                                    style: const TextStyle(color: AppColors.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isAdmin) ...[
                        const SizedBox(height: 12),
                        FutureBuilder<Map<String, int>>(
                          future: _stats(),
                          builder: (context, snap) {
                            final d = snap.data;
                            String v(String k) => d == null ? '–' : '${d[k]}';
                            return Row(
                              children: [
                                _stat('Arday', v('students'), const Color(0xFF0E8A2B)),
                                const SizedBox(width: 10),
                                _stat('Macallin', v('teachers'), const Color(0xFF1E88E5)),
                                const SizedBox(width: 10),
                                _stat('Fasal', v('classes'), const Color(0xFF5B3CA8)),
                              ],
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.92,
                        children: [for (final t in tiles) _tile(context, t)],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE4E9E6)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color),
            ),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, _T t) {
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
}
