import 'package:flutter/material.dart';

import '../core/roles.dart';
import '../core/supabase_service.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'user_sheets.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key, required this.role, required this.canManage});

  final UserRole role;
  final bool canManage;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  int _rev = 0;
  String _q = '';

  bool get _isTeacher => widget.role == UserRole.teacher;

  Future<List<Map<String, dynamic>>> _load() async {
    return await db
        .from('profiles')
        .select('id, full_name, student_code, is_active, class_id, classes(name)')
        .eq('role', widget.role.name)
        .order('full_name');
  }

  Future<void> _add() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddUserSheet(role: widget.role),
    );
    if (ok == true && mounted) setState(() => _rev++);
  }

  Future<void> _manage(Map<String, dynamic> u) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ManageUserSheet(user: u, role: widget.role),
    );
    if (changed == true && mounted) setState(() => _rev++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kAppBar(_isTeacher ? 'Macallimiin' : 'Ardayda'),
      floatingActionButton: widget.canManage
          ? FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.person_add),
              label: Text(_isTeacher ? 'Macallin cusub' : 'Arday cusub'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: inputDeco('Raadi magac ama ID', icon: Icons.search),
            ),
          ),
          Expanded(
            child: FutureView<List<Map<String, dynamic>>>(
              key: ValueKey(_rev),
              load: _load,
              builder: (context, all) {
                final rows = all.where((u) {
                  if (_q.isEmpty) return true;
                  return '${u['full_name']}'.toLowerCase().contains(_q) ||
                      '${u['student_code']}'.toLowerCase().contains(_q);
                }).toList();
                if (rows.isEmpty) {
                  return emptyList(Icons.people_outline, 'Cidna lama helin.');
                }
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    for (final u in rows)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE4E9E6)),
                        ),
                        child: ListTile(
                          onTap: widget.canManage ? () => _manage(u) : null,
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFE6F6E8),
                            child: Text(
                              initials('${u['full_name']}'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                          title: Text(
                            '${u['full_name']}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            [
                              '${u['student_code'] ?? '-'}',
                              if (u['classes'] is Map) '${(u['classes'] as Map)['name']}',
                            ].join('  •  '),
                          ),
                          trailing: u['is_active'] == true
                              ? (widget.canManage ? const Icon(Icons.chevron_right) : null)
                              : const StatusChip(
                                  text: 'La damiyay',
                                  color: Color(0xFFD64545),
                                  bg: Color(0xFFFCE7E7),
                                ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
