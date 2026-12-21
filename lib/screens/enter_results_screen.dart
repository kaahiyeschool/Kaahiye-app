import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class EnterResultsScreen extends StatefulWidget {
  const EnterResultsScreen({super.key});

  @override
  State<EnterResultsScreen> createState() => _EnterResultsScreenState();
}

class _EnterResultsScreenState extends State<EnterResultsScreen> {
  static const _subjects = [
    'Xisaab', 'Ingiriisi', 'Soomaali', 'Carabi',
    'Sayniska', 'Diinta', 'Taariikh', 'Juqraafi',
  ];

  List<Map<String, dynamic>> _exams = [];
  List<Map<String, dynamic>> _classes = [];
  String? _examId;
  String? _classId;
  final _subject = TextEditingController();
  final _max = TextEditingController(text: '100');
  List<Map<String, dynamic>> _students = [];
  final Map<String, TextEditingController> _scores = {};
  bool _ready = false;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _subject.dispose();
    _max.dispose();
    _disposeScores();
    super.dispose();
  }

  void _disposeScores() {
    for (final c in _scores.values) {
      c.dispose();
    }
    _scores.clear();
  }

  Future<void> _loadExams() async {
    _exams = await db
        .from('exams')
        .select('id, name, exam_date')
        .order('exam_date', ascending: false);
  }

  Future<void> _init() async {
    try {
      _classes = await loadClasses();
      await _loadExams();
    } catch (_) {
      _error = 'Xogta lama soo qaadi karin. Hubi internet-ka.';
    }
    if (!mounted) return;
    setState(() => _ready = true);
  }

  Future<void> _newExam() async {
    final name = TextEditingController();
    final term = TextEditingController();
    var date = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Imtixaan cusub'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: inputDeco('Magaca (tusaale: Imtixaanka Dhexe)')),
              const SizedBox(height: 10),
              TextField(controller: term, decoration: inputDeco('Term (ikhtiyaari)')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) setD(() => date = d);
                },
                icon: const Icon(Icons.event),
                label: Text(fmtDate(isoDate(date))),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Jooji')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Samee')),
          ],
        ),
      ),
    );
    final n = name.text.trim();
    final t = term.text.trim();
    name.dispose();
    term.dispose();
    if (ok != true || n.isEmpty) return;
    try {
      final row = await db
          .from('exams')
          .insert({'name': n, 'term': t.isEmpty ? null : t, 'exam_date': isoDate(date)})
          .select('id')
          .single();
      await _loadExams();
      if (!mounted) return;
      setState(() => _examId = '${row['id']}');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Imtixaanka lama samayn karin.')),
      );
    }
  }

  Future<void> _loadStudents() async {
    final cid = _classId;
    final eid = _examId;
    final subject = _subject.text.trim();
    if (cid == null || eid == null || subject.isEmpty) {
      setState(() => _error = 'Dooro imtixaan, fasal, oo qor maadada.');
      return;
    }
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
      final res = ids.isEmpty
          ? <Map<String, dynamic>>[]
          : await db
              .from('exam_results')
              .select('student_id, score')
              .eq('exam_id', eid)
              .eq('subject', subject)
              .inFilter('student_id', ids);
      final existing = {for (final r in res) '${r['student_id']}': r['score']};
      _disposeScores();
      for (final id in ids) {
        final v = existing[id];
        _scores[id] = TextEditingController(
          text: v == null ? '' : ((v as num) == v.roundToDouble() ? v.toInt().toString() : v.toString()),
        );
      }
      if (!mounted) return;
      setState(() {
        _students = studs;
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

  Future<void> _save() async {
    final eid = _examId;
    final subject = _subject.text.trim();
    final max = double.tryParse(_max.text.trim().replaceAll(',', '.'));
    if (eid == null || subject.isEmpty || max == null || max <= 0) {
      setState(() => _error = 'Hubi imtixaanka, maadada iyo darajada ugu sarreysa.');
      return;
    }
    final rows = <Map<String, dynamic>>[];
    for (final s in _students) {
      final text = _scores['${s['id']}']?.text.trim() ?? '';
      if (text.isEmpty) continue;
      final v = double.tryParse(text.replaceAll(',', '.'));
      if (v == null || v < 0 || v > max) {
        setState(() => _error = 'Dhibcaha ${s['full_name']} waa khalad (0 - ${max.toStringAsFixed(0)}).');
        return;
      }
      rows.add({
        'exam_id': eid,
        'student_id': s['id'],
        'subject': subject,
        'score': v,
        'max_score': max,
      });
    }
    if (rows.isEmpty) {
      setState(() => _error = 'Geli ugu yaraan hal natiijo.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await db.from('exam_results').upsert(rows, onConflict: 'exam_id,student_id,subject');
      messenger.showSnackBar(SnackBar(content: Text('${rows.length} natiijo waa la keydiyay ✅')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Lama keydin. Hubi internet-ka ama ogolaanshaha.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar('Geli Natiijo'),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _examId,
                        isExpanded: true,
                        decoration: inputDeco('Imtixaanka'),
                        items: [
                          for (final e in _exams)
                            DropdownMenuItem(
                              value: '${e['id']}',
                              child: Text(
                                '${e['name']} • ${fmtDate(e['exam_date'])}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() {
                          _examId = v;
                          _students = [];
                        }),
                      ),
                    ),
                    IconButton.filled(
                      onPressed: _newExam,
                      icon: const Icon(Icons.add),
                      tooltip: 'Imtixaan cusub',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _classId,
                  decoration: inputDeco('Fasalka'),
                  items: [
                    for (final c in _classes)
                      DropdownMenuItem(value: '${c['id']}', child: Text('${c['name']}')),
                  ],
                  onChanged: (v) => setState(() {
                    _classId = v;
                    _students = [];
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _subject,
                        textCapitalization: TextCapitalization.words,
                        decoration: inputDeco('Maadada'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _max,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: inputDeco('Ugu badnaan'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in _subjects)
                      ActionChip(label: Text(s), onPressed: () => setState(() => _subject.text = s)),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _loading ? null : _loadStudents,
                  icon: const Icon(Icons.people),
                  label: const Text('Soo qaad ardayda'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                if (_error != null) ...[const SizedBox(height: 12), ErrorBox(_error!)],
                const SizedBox(height: 12),
                if (_loading) const Center(child: CircularProgressIndicator()),
                if (!_loading && _students.isEmpty && _scores.isEmpty)
                  const SizedBox.shrink(),
                for (final s in _students)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE4E9E6)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${s['full_name']}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: _scores['${s['id']}'],
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(hintText: '-'),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_students.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save),
                    label: Text(_saving ? 'Waa la keydinayaa...' : 'Keydi natiijooyinka'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      minimumSize: const Size.fromHeight(54),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
