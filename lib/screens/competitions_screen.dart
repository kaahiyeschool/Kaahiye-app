import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class CompetitionsBody extends StatelessWidget {
  const CompetitionsBody({super.key});

  Future<List<Map<String, dynamic>>> _load() async {
    final rows = await db
        .from('competitions')
        .select('title, description, event_date, status, result_summary')
        .order('event_date', ascending: false)
        .limit(50);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return FutureView<List<Map<String, dynamic>>>(
      load: _load,
      builder: (context, rows) {
        if (rows.isEmpty) {
          return emptyList(Icons.emoji_events, 'Tartan ma jiro hadda.');
        }
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            for (final r in rows)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE4E9E6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_events,
                            color: Color(0xFFE0A100), size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${r['title']}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _status('${r['status']}'),
                      ],
                    ),
                    if (r['description'] != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${r['description']}',
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),
                    ],
                    if (r['result_summary'] != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4DC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '🏆 ${r['result_summary']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (r['event_date'] != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        fmtDate(r['event_date']),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _status(String s) {
    switch (s) {
      case 'ongoing':
        return const StatusChip(
          text: 'Socda',
          color: Color(0xFF0E8A2B),
          bg: Color(0xFFE6F6E8),
        );
      case 'finished':
        return const StatusChip(
          text: 'Dhamaaday',
          color: Color(0xFF475467),
          bg: Color(0xFFEEF0F2),
        );
      default:
        return const StatusChip(
          text: 'Soo socda',
          color: Color(0xFF1565C0),
          bg: Color(0xFFE5F0FD),
        );
    }
  }
}

class CompetitionsScreen extends StatelessWidget {
  const CompetitionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Tartamo'),
      body: const CompetitionsBody(),
    );
  }
}
