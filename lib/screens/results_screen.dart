import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class _ExamGroup {
  _ExamGroup(this.name, this.date);
  final String name;
  final String date;
  final List<Map<String, dynamic>> items = [];

  double get percent {
    var total = 0.0;
    for (final r in items) {
      total += (r['score'] as num) / (r['max_score'] as num) * 100;
    }
    return items.isEmpty ? 0 : total / items.length;
  }
}

String _grade(double pct) {
  if (pct >= 90) return 'A+';
  if (pct >= 80) return 'A';
  if (pct >= 70) return 'B';
  if (pct >= 60) return 'C';
  if (pct >= 50) return 'D';
  return 'F';
}

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  Future<List<_ExamGroup>> _load() async {
    final uid = db.auth.currentUser?.id ?? '';
    final rows = await db
        .from('exam_results')
        .select('subject, score, max_score, exams(name, exam_date)')
        .eq('student_id', uid);
    final groups = <String, _ExamGroup>{};
    for (final r in rows) {
      final exam = r['exams'];
      final name = exam is Map ? '${exam['name']}' : 'Imtixaan';
      final date = exam is Map ? '${exam['exam_date']}' : '';
      final g = groups.putIfAbsent('$name|$date', () => _ExamGroup(name, date));
      g.items.add(r);
    }
    final list = groups.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    for (final g in list) {
      g.items.sort((a, b) => '${a['subject']}'.compareTo('${b['subject']}'));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Natiijo Imtixaan'),
      body: FutureView<List<_ExamGroup>>(
        load: _load,
        builder: (context, groups) {
          if (groups.isEmpty) {
            return emptyList(Icons.description, 'Wali natiijo lama geliyin.');
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              for (final g in groups)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE4E9E6)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F1FB),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    fmtDate(g.date),
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${g.percent.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.blue,
                                  ),
                                ),
                                Text(
                                  'Darajo ${_grade(g.percent)}',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      for (final r in g.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${r['subject']}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${_num(r['score'])} / ${_num(r['max_score'])}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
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

  static String _num(dynamic v) {
    final n = v as num;
    return n == n.roundToDouble() ? n.toInt().toString() : n.toString();
  }
}
