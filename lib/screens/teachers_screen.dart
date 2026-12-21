import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../widgets/common.dart';

class TeachersScreen extends StatelessWidget {
  const TeachersScreen({super.key});

  Future<List<Map<String, dynamic>>> _load() async {
    final data = await db.rpc('list_teachers');
    return List<Map<String, dynamic>>.from(data as List);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Macallimiin'),
      body: FutureView<List<Map<String, dynamic>>>(
        load: _load,
        builder: (context, rows) {
          if (rows.isEmpty) {
            return emptyList(Icons.groups, 'Macallimiin lama diiwaangelin.');
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              for (final r in rows)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE4E9E6)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE5F0FD),
                        child: Text(
                          initials('${r['full_name']}'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          '${r['full_name']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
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
}
