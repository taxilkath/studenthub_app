import 'college.dart';

/// Which app shell a signed-in user gets.
enum Role { student, agent, admin }

class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.firstname,
    required this.fullname,
    required this.email,
    required this.permissions,
    this.organization,
  });

  factory CurrentUser.fromGraphql(Map<String, dynamic> user) => CurrentUser(
    id: user['id'] as String,
    firstname: user['firstname'] as String? ?? '',
    fullname: user['fullname'] as String? ?? '',
    email: user['email'] as String? ?? '',
    permissions: ((user['permissions'] as Map<String, dynamic>?)?['names'] as List? ?? const []).cast<String>().toSet(),
    organization: (user['organization'] as Map<String, dynamic>?)?['name'] as String?,
  );

  final String id;
  final String firstname;
  final String fullname;
  final String email;
  final Set<String> permissions;

  /// The organisation's name; for students, their college.
  final String? organization;

  College? get college => College.of(organization: organization, email: email);

  /// Same rule as Zammad's `hasPermission`: `admin` covers `admin.users`, and so on.
  bool can(String permission) =>
      permissions.any((granted) => granted == permission || permission.startsWith('$granted.'));

  bool get isAdmin => permissions.any((granted) => granted == 'admin' || granted.startsWith('admin.'));

  /// Students are customers without agent rights, as the web UI decides (`isCustomer` in `LayoutPage.vue`).
  Role get role {
    if (isAdmin) return Role.admin;
    if (can('ticket.agent')) return Role.agent;
    return Role.student;
  }
}
