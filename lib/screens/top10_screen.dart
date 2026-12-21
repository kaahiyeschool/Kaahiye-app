import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class Top10Screen extends StatelessWidget {
  const Top10Screen({super.key});

  Future<List<Map<String, dynamic>>> _load() async {
    final data = await db.rpc('top_students', params: {'lim': 10});
    return List<Map<String, dynamic>>.from(data as List);
  }

  static const _medals = [
    Color(0xFFE0A100),
    Color(0xFF8E9AA5),
    Color(0xFFB36B2E),
  ];

  @override
  Widget build(BuildContext context) {
    final me = db.auth.currentUser?.id;
    return Scaffold(
      appBar: kAppBar('Top 10 Ardayda'),
      body: FutureView<List<Map<String, dynamic>>>(
        load: _load,
        builder: (context, rows) {
          if (rows.isEmpty) {
            return emptyList(Icons.workspace_premium, 'Wali natiijo lama geliyin.');
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Celceliska natiijada imtixaankii ugu dambeeyay',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
              for (final r in rows)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: r['student_id'] == me
                        ? const Color(0xFFE8F1FB)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: r['student_id'] == me
                          ? AppColors.blue
                          : const Color(0xFFE4E9E6),
                    ),
                  ),
                  child: Row(
                    children: [
                      _badge((r['place'] as num).toInt()),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r['full_name']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (r['class_name'] != null)
                              Text(
                                '${r['class_name']}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '${r['avg_percent']}%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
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

  Widget _badge(int place) {
    if (place >= 1 && place <= 3) {
      return Icon(Icons.emoji_events, size: 34, color: _medals[place - 1]);
    }
    return CircleAvatar(
      radius: 17,
      backgroundColor: const Color(0xFFEEF0F2),
      child: Text(
        '$place',
        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
      ),
    );
  }
}
