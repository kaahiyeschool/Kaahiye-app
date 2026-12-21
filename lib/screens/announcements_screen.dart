import 'package:flutter/material.dart';

import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'forms.dart';

const _audience = {
  'public': 'Dadweyne',
  'all': 'Dhammaan',
  'students': 'Ardayda',
  'teachers': 'Macallimiinta',
  'parents': 'Waalidiinta',
};

class AnnouncementsBody extends StatelessWidget {
  const AnnouncementsBody({super.key});

  Future<List<Map<String, dynamic>>> _load() async {
    final rows = await db
        .from('announcements')
        .select('title, body, audience, created_at')
        .order('created_at', ascending: false)
        .limit(50);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return FutureView<List<Map<String, dynamic>>>(
      load: _load,
      builder: (context, rows) {
        if (rows.isEmpty) {
          return emptyList(Icons.campaign, 'Ogeysiis ma jiro hadda.');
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
                        const Icon(Icons.campaign,
                            color: Color(0xFF7B3FC4), size: 22),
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
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${r['body']}',
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        StatusChip(
                          text: _audience['${r['audience']}'] ?? '${r['audience']}',
                          color: const Color(0xFF7B3FC4),
                          bg: const Color(0xFFEFE8FB),
                        ),
                        const Spacer(),
                        Text(
                          fmtDate(r['created_at']),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key, this.canPost = false});

  final bool canPost;

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  int _rev = 0;

  Future<void> _post() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AnnouncementFormSheet(),
    );
    if (ok == true && mounted) setState(() => _rev++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Ogeysiisyo'),
      floatingActionButton: widget.canPost
          ? FloatingActionButton.extended(
              onPressed: _post,
              icon: const Icon(Icons.add),
              label: const Text('Ogeysiis cusub'),
            )
          : null,
      body: AnnouncementsBody(key: ValueKey(_rev)),
    );
  }
}
