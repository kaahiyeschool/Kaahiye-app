import 'supabase_service.dart';

Future<List<Map<String, dynamic>>> loadClasses() async {
  return await db.from('classes').select('id, name').order('name');
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
