import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  static const _opts = {
    'present': 'Jooga',
    'absent': 'Maqan',
    'late': 'Daahay',
    'excused': 'Fasax',
  };

  List<Map<String, dynamic>> _classes = [];
  String? _classId;
  DateTime _date = DateTime.now();
  List<Map<String, dynamic>> _students = [];
  final Map<String, String> _status = {};
  bool _ready = false;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final c = await loadClasses();
      if (!mounted) return;
      setState(() {
        _classes = c;
        _ready = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ready = true;
        _error = 'Fasallada lama helin. Hubi internet-ka.';
      });
    }
  }

  Future<void> _loadStudents() async {
    final cid = _classId;
    if (cid == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final studs = await db
          .from('profiles')
          .select('id, full_name')
          .eq('role', 'student')
          .eq('class_id', cid)
          .eq('is_active', true)
          .order('full_name');
      final ids = studs.map((s) => '${s['id']}').toList();
      final att = ids.isEmpty
          ? <Map<String, dynamic>>[]
          : await db
              .from('attendance')
              .select('student_id, status')
              .eq('date', isoDate(_date))
              .inFilter('student_id', ids);
      final existing = {for (final a in att) '${a['student_id']}': '${a['status']}'};
      if (!mounted) return;
      setState(() {
        _students = studs;
        _status
          ..clear()
          ..addEntries(ids.map((id) => MapEntry(id, existing[id] ?? 'present')));
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Xogta lama soo qaadi karin.';
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d == null) return;
    setState(() => _date = d);
    await _loadStudents();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final uid = db.auth.currentUser?.id;
      final rows = [
        for (final s in _students)
          {
            'student_id': s['id'],
            'date': isoDate(_date),
            'status': _status['${s['id']}'] ?? 'present',
            'marked_by': uid,
          },
      ];
      await db.from('attendance').upsert(rows, onConflict: 'student_id,date');
      messenger.showSnackBar(const SnackBar(content: Text('Xaadirinta waa la keydiyay ✅')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Lama keydin. Hubi internet-ka ama ogolaanshaha.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Color _color(String s) {
    switch (s) {
      case 'absent':
        return const Color(0xFFD64545);
      case 'late':
        return const Color(0xFFD98200);
      case 'excused':
        return const Color(0xFF1565C0);
      default:
        return AppColors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Qaado Xaadirin'),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _classId,
                          decoration: inputDeco('Fasalka'),
                          items: [
                            for (final c in _classes)
                              DropdownMenuItem(value: '${c['id']}', child: Text('${c['name']}')),
                          ],
                          onChanged: (v) {
                            setState(() => _classId = v);
                            _loadStudents();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.event),
                        label: Text(fmtDate(isoDate(_date))),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                      ),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: ErrorBox(_error!),
                  ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _classId == null
                          ? const Center(child: Text('Dooro fasal si aad u bilowdo.'))
                          : _students.isEmpty
                              ? const Center(child: Text('Fasalkan arday ma jiro.'))
                              : ListView(
                                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  children: [
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () => setState(() {
                                          for (final k in _status.keys.toList()) {
                                            _status[k] = 'present';
                                          }
                                        }),
                                        icon: const Icon(Icons.done_all),
                                        label: const Text('Dhammaan jooga'),
                                      ),
                                    ),
                                    for (final s in _students)
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: const Color(0xFFE4E9E6)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${s['full_name']}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 8,
                                              children: [
                                                for (final e in _opts.entries)
                                                  ChoiceChip(
                                                    label: Text(e.value),
                                                    selected: _status['${s['id']}'] == e.key,
                                                    selectedColor: _color(e.key),
                                                    labelStyle: TextStyle(
                                                      color: _status['${s['id']}'] == e.key
                                                          ? Colors.white
                                                          : AppColors.ink,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                    checkmarkColor: Colors.white,
                                                    onSelected: (_) => setState(
                                                      () => _status['${s['id']}'] = e.key,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                ),
                if (_students.isNotEmpty)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.save),
                        label: Text(_saving ? 'Waa la keydinayaa...' : 'Keydi xaadirinta'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          minimumSize: const Size.fromHeight(54),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
