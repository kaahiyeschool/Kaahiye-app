import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

SupabaseClient get db => Supabase.instance.client;

class AppException implements Exception {
  const AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthService {
  /// Haddii la geliyo ID (aan @ lahayn), waxaa loo beddelaa email: ID@kpss.app
  static const idDomain = 'kpss.app';

  static String toEmail(String input) {
    final v = input.trim().toLowerCase();
    return v.contains('@') ? v : '$v@$idDomain';
  }

  static Future<UserProfile?> currentProfile() async {
    final user = db.auth.currentUser;
    if (user == null) return null;
    final row = await db
        .from('profiles')
        .select('id, full_name, role, student_code, is_active, classes(name)')
        .eq('id', user.id)
        .maybeSingle();
    if (row == null) return null;
    return UserProfile.fromMap(row);
  }

  static Future<UserProfile> signIn(String identifier, String password) async {
    await db.auth.signInWithPassword(
      email: toEmail(identifier),
      password: password,
    );
    final p = await currentProfile();
    if (p == null || !p.isActive) {
      await db.auth.signOut();
      throw const AppException(
        'Akoonkan wali lama diiwaangelin dugsiga. La xiriir maamulka.',
      );
    }
    return p;
  }

  static Future<void> signOut() => db.auth.signOut();
}

/// Maamulaha: samee akoon / beddel password (Edge Function 'manage-users')
class UserAdmin {
  static Future<void> call(Map<String, dynamic> body) async {
    try {
      final res = await db.functions.invoke('manage-users', body: body);
      final data = res.data;
      if (data is Map && data['error'] != null) {
        throw AppException('${data['error']}');
      }
    } on FunctionException catch (e) {
      final d = e.details;
      throw AppException(
        d is Map && d['error'] != null
            ? '${d['error']}'
            : 'Khalad server-ka ah (${e.status}).',
      );
    }
  }
}
