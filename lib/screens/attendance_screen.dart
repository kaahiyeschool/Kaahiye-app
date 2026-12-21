import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  static const _labels = {
    'present': 'Soo xaadiray',
    'absent': 'Maqnaa',
    'late': 'Daahay',
    'excused': 'Fasax',
  };
  static const _colors = {
    'present': Color(0xFF0E8A2B),
    'absent': Color(0xFFD64545),
    'late': Color(0xFFD98200),
    'excused': Color(0xFF1565C0),
  };
  static const _bgs = {
    'present': Color(0xFFE6F6E8),
    'absent': Color(0xFFFCE7E7),
    'late': Color(0xFFFFF4DC),
    'excused': Color(0xFFE5F0FD),
  };

  Future<List<Map<String, dynamic>>> _load() async {
    final uid = db.auth.currentUser?.id ?? '';
    final rows = await db
        .from('attendance')
        .select('date, status')
        .eq('student_id', uid)
        .order('date', ascending: false)
        .limit(120);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Xaadirin'),
      body: FutureView<List<Map<String, dynamic>>>(
        load: _load,
        builder: (context, rows) {
          if (rows.isEmpty) {
            return emptyList(Icons.event_available, 'Wali xaadirin lama diiwaangelin.');
          }
          final counts = <String, int>{
            'present': 0, 'absent': 0, 'late': 0, 'excused': 0,
          };
          for (final r in rows) {
            final s = '${r['status']}';
            counts[s] = (counts[s] ?? 0) + 1;
          }
          final attended = counts['present']! + counts['late']!;
          final pct = (attended * 100 / rows.length).round();
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Xaadiritaankaaga ${rows.length} maalmood ee u dambeeyay',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in _labels.keys)
                    StatusChip(
                      text: '${_labels[k]}: ${counts[k]}',
                      color: _colors[k]!,
                      bg: _bgs[k]!,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final r in rows)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE4E9E6)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          fmtDate(r['date']),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      StatusChip(
                        text: _labels['${r['status']}'] ?? '${r['status']}',
                        color: _colors['${r['status']}'] ?? AppColors.muted,
                        bg: _bgs['${r['status']}'] ?? const Color(0xFFEEEEEE),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
