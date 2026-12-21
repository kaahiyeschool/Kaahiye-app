import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/supabase_service.dart';
import '../widgets/common.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  int _rev = 0;

  Future<void> _add() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fasal cusub'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: inputDeco('Magaca fasalka (tusaale: Form 4A)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Jooji'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(c.text.trim()),
            child: const Text('Ku dar'),
          ),
        ],
      ),
    );
    c.dispose();
    if (name == null || name.isEmpty) return;
    try {
      await db.from('classes').insert({'name': name});
      if (mounted) setState(() => _rev++);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lama darin. Fasalkaas laga yaabaa inuu jiro.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Fasallada'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Fasal cusub'),
      ),
      body: FutureView<List<Map<String, dynamic>>>(
        key: ValueKey(_rev),
        load: loadClasses,
        builder: (context, rows) {
          if (rows.isEmpty) {
            return emptyList(Icons.class_outlined, 'Wali fasal lama darin.');
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final c in rows)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE4E9E6)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.class_outlined, color: Color(0xFF1565C0)),
                      const SizedBox(width: 14),
                      Text(
                        '${c['name']}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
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
