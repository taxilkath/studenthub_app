import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/core/auth/current_user.dart';

CurrentUser userWith(List<String> permissions) => CurrentUser.fromGraphql({
  'id': 'gid://zammad/User/2',
  'firstname': 'Sam',
  'fullname': 'Sam Student',
  'email': 'sam@example.com',
  'permissions': {'names': permissions},
});

void main() {
  test('a customer without agent rights is a student', () {
    expect(userWith(['ticket.customer', 'user_preferences']).role, Role.student);
  });

  test('an agent who is also a customer is an agent', () {
    expect(userWith(['ticket.customer', 'ticket.agent']).role, Role.agent);
  });

  test('any admin permission makes an admin', () {
    expect(userWith(['ticket.agent', 'admin.user']).role, Role.admin);
    expect(userWith(['admin']).role, Role.admin);
  });

  test('a parent permission covers its children', () {
    final user = userWith(['ticket']);

    expect(user.can('ticket.agent'), isTrue);
    expect(user.can('admin.user'), isFalse);
  });

  test('a user without permissions is a student', () {
    expect(CurrentUser.fromGraphql({'id': 'gid://zammad/User/3'}).role, Role.student);
  });
}
