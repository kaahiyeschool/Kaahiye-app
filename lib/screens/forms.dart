import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/supabase_service.dart';
import '../widgets/common.dart';

class AnnouncementFormSheet extends StatefulWidget {
  const AnnouncementFormSheet({super.key});

  @override
  State<AnnouncementFormSheet> createState() => _AnnouncementFormSheetState();
}

class _AnnouncementFormSheetState extends State<AnnouncementFormSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _audience = 'all';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      setState(() => _error = 'Geli cinwaan iyo qoraal.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await db.from('announcements').insert({
        'title': _title.text.trim(),
        'body': _body.text.trim(),
        'audience': _audience,
        'created_by': db.auth.currentUser?.id,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Lama dirin. Hubi internet-ka ama ogolaanshaha.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: 'Ogeysiis cusub',
      children: [
        TextField(controller: _title, decoration: inputDeco('Cinwaanka')),
        const SizedBox(height: 12),
        TextField(
          controller: _body,
          minLines: 3,
          maxLines: 6,
          decoration: inputDeco('Qoraalka'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _audience,
          decoration: inputDeco('Loogu talagalay'),
          items: const [
            DropdownMenuItem(value: 'all', child: Text('Dhammaan (logged-in)')),
            DropdownMenuItem(value: 'public', child: Text('Dadweyne (kasta)')),
            DropdownMenuItem(value: 'students', child: Text('Ardayda')),
            DropdownMenuItem(value: 'teachers', child: Text('Macallimiinta')),
            DropdownMenuItem(value: 'parents', child: Text('Waalidiinta')),
          ],
          onChanged: (v) => setState(() => _audience = v ?? 'all'),
        ),
        if (_error != null) ...[const SizedBox(height: 12), ErrorBox(_error!)],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(_busy ? 'Waa la dirayaa...' : 'Dir ogeysiiska'),
        ),
      ],
    );
  }
}

class CompetitionFormSheet extends StatefulWidget {
  const CompetitionFormSheet({super.key});

  @override
  State<CompetitionFormSheet> createState() => _CompetitionFormSheetState();
}

class _CompetitionFormSheetState extends State<CompetitionFormSheet> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _result = TextEditingController();
  DateTime? _date;
  String _status = 'upcoming';
  bool _public = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _result.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Geli magaca tartanka.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await db.from('competitions').insert({
        'title': _title.text.trim(),
        'description': _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        'event_date': _date == null ? null : isoDate(_date!),
        'status': _status,
        'result_summary':
            _result.text.trim().isEmpty ? null : _result.text.trim(),
        'is_public': _public,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Lama keydin. Hubi internet-ka ama ogolaanshaha.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: 'Tartan cusub',
      children: [
        TextField(controller: _title, decoration: inputDeco('Magaca tartanka')),
        const SizedBox(height: 12),
        TextField(
          controller: _desc,
          minLines: 2,
          maxLines: 4,
          decoration: inputDeco('Faahfaahin (ikhtiyaari)'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.event),
          label: Text(_date == null ? 'Dooro taariikhda' : fmtDate(isoDate(_date!))),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _status,
          decoration: inputDeco('Xaaladda'),
          items: const [
            DropdownMenuItem(value: 'upcoming', child: Text('Soo socda')),
            DropdownMenuItem(value: 'ongoing', child: Text('Socda')),
            DropdownMenuItem(value: 'finished', child: Text('Dhamaaday')),
          ],
          onChanged: (v) => setState(() => _status = v ?? 'upcoming'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _result,
          decoration: inputDeco('Natiijada / guuleystayaasha (ikhtiyaari)'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Dadweynuhu arki karaan'),
          value: _public,
          onChanged: (v) => setState(() => _public = v),
        ),
        if (_error != null) ...[ErrorBox(_error!), const SizedBox(height: 12)],
        FilledButton(
          onPressed: _busy ? null : _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(_busy ? 'Waa la keydinayaa...' : 'Keydi'),
        ),
      ],
    );
  }
}
