import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/roles.dart';
import '../core/supabase_service.dart';
import '../widgets/common.dart';

class AddUserSheet extends StatefulWidget {
  const AddUserSheet({super.key, required this.role});

  final UserRole role;

  @override
  State<AddUserSheet> createState() => _AddUserSheetState();
}

class _AddUserSheetState extends State<AddUserSheet> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _pass = TextEditingController();
  String? _classId;
  String? _error;
  bool _busy = false;
  late final Future<List<Map<String, dynamic>>> _classes =
      widget.role == UserRole.student
          ? loadClasses()
          : Future.value(<Map<String, dynamic>>[]);

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await UserAdmin.call({
        'action': 'create',
        'identifier': _id.text.trim(),
        'password': _pass.text,
        'full_name': _name.text.trim(),
        'role': widget.role.name,
        'class_id': _classId,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Xiriirka internet-ka hubi, kadibna isku day mar kale.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.role == UserRole.student;
    return SheetBody(
      title: isStudent ? 'Arday cusub' : 'Macallin cusub',
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: inputDeco('Magaca oo buuxa', icon: Icons.person_outline),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _id,
          autocorrect: false,
          decoration: inputDeco('ID-ga gelitaanka (tusaale: kps002)', icon: Icons.badge_outlined),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pass,
          autocorrect: false,
          decoration: inputDeco('Password (ugu yaraan 6)', icon: Icons.lock_outline),
        ),
        if (isStudent) ...[
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _classes,
            builder: (context, snap) {
              final list = snap.data ?? const <Map<String, dynamic>>[];
              if (snap.connectionState == ConnectionState.done && list.isEmpty) {
                return const Text('Marka hore ku dar fasal (Fasallada).');
              }
              return DropdownButtonFormField<String>(
                value: _classId,
                decoration: inputDeco('Fasalka', icon: Icons.class_outlined),
                items: [
                  for (final c in list)
                    DropdownMenuItem(value: '${c['id']}', child: Text('${c['name']}')),
                ],
                onChanged: (v) => setState(() => _classId = v),
              );
            },
          ),
        ],
        if (_error != null) ...[const SizedBox(height: 12), ErrorBox(_error!)],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(_busy ? 'Waa la sameynayaa...' : 'Samee akoonka'),
        ),
      ],
    );
  }
}

class ManageUserSheet extends StatefulWidget {
  const ManageUserSheet({super.key, required this.user, required this.role});

  final Map<String, dynamic> user;
  final UserRole role;

  @override
  State<ManageUserSheet> createState() => _ManageUserSheetState();
}

class _ManageUserSheetState extends State<ManageUserSheet> {
  bool _busy = false;
  String? _error;

  String get _id => '${widget.user['id']}';
  bool get _active => widget.user['is_active'] == true;

  Future<void> _run(Future<void> Function() action, String okMsg) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      nav.pop(true);
      messenger.showSnackBar(SnackBar(content: Text(okMsg)));
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Waa fashilmay. Hubi internet-ka.';
      });
    }
  }

  Future<void> _resetPassword() async {
    final c = TextEditingController();
    final pw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Password cusub'),
        content: TextField(
          controller: c,
          autofocus: true,
          autocorrect: false,
          decoration: inputDeco('Password (ugu yaraan 6)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Jooji'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(c.text),
            child: const Text('Beddel'),
          ),
        ],
      ),
    );
    c.dispose();
    if (pw == null || pw.isEmpty) return;
    await _run(
      () => UserAdmin.call({'action': 'reset_password', 'user_id': _id, 'password': pw}),
      'Password-ka waa la beddelay',
    );
  }

  Future<void> _changeClass() async {
    final classes = await loadClasses();
    if (!mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Dooro fasalka'),
        children: [
          for (final c in classes)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop('${c['id']}'),
              child: Text('${c['name']}', style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await _run(() async {
      await db.from('profiles').update({'class_id': picked}).eq('id', _id);
    }, 'Fasalka waa la beddelay');
  }

  Future<void> _toggleActive() async {
    await _run(() async {
      await db.from('profiles').update({'is_active': !_active}).eq('id', _id);
    }, _active ? 'Akoonka waa la damiyay' : 'Akoonka waa la furay');
  }

  @override
  Widget build(BuildContext context) {
    final cls = widget.user['classes'];
    final className = cls is Map ? cls['name'] : null;
    return SheetBody(
      title: '${widget.user['full_name']}',
      children: [
        Text(
          'ID: ${widget.user['student_code'] ?? '-'}'
          '${className != null ? '  •  $className' : ''}'
          '${_active ? '' : '  •  La damiyay'}',
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _busy ? null : _resetPassword,
          icon: const Icon(Icons.lock_reset),
          label: const Text('Beddel password-ka'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        if (widget.role == UserRole.student) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _changeClass,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Beddel fasalka'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy ? null : _toggleActive,
          icon: Icon(_active ? Icons.block : Icons.check_circle_outline),
          label: Text(_active ? 'Dami akoonka' : 'Fur akoonka'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _active ? const Color(0xFFD64545) : const Color(0xFF0E8A2B),
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        if (_error != null) ...[const SizedBox(height: 12), ErrorBox(_error!)],
      ],
    );
  }
}
