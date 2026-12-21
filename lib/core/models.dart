import 'roles.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.role,
    this.className,
    this.studentCode,
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final UserRole role;
  final String? className;
  final String? studentCode;
  final bool isActive;

  factory UserProfile.fromMap(Map<String, dynamic> m) {
    final roleName = '${m['role']}';
    final cls = m['classes'];
    return UserProfile(
      id: '${m['id']}',
      fullName: '${m['full_name']}',
      role: UserRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => UserRole.public,
      ),
      className: cls is Map ? cls['name'] as String? : null,
      studentCode: m['student_code'] as String?,
      isActive: (m['is_active'] as bool?) ?? true,
    );
  }
}
