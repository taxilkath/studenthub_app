import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import 'current_user.dart';

const _currentUserQuery = r'''
query currentUser {
  currentUser { id firstname fullname email organization { name } permissions { names } }
}''';

const _loginMutation = r'''
mutation login($input: LoginInput!) {
  login(input: $input) {
    session { id }
    errors { message field }
    twoFactorRequired { defaultTwoFactorAuthenticationMethod }
  }
}''';

const _logoutMutation = 'mutation logout { logout { success } }';

class LoginFailure implements Exception {
  const LoginFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The signed-in user, or null when signed out. Restores the saved session at start-up.
class AuthController extends AsyncNotifier<CurrentUser?> {
  ApiClient get _api => ref.read(apiClientProvider);

  @override
  Future<CurrentUser?> build() => _fetchCurrentUser();

  Future<CurrentUser?> _fetchCurrentUser() async {
    try {
      final data = await _api.graphql(_currentUserQuery);
      final user = data['currentUser'] as Map<String, dynamic>?;
      return user == null ? null : CurrentUser.fromGraphql(user);
    } on GraphqlException catch (error) {
      if (error.isNotAuthorized) return null;
      rethrow;
    }
  }

  Future<void> signIn({required String login, required String password}) async {
    final data = await _api.graphql(
      _loginMutation,
      variables: {
        'input': {'login': login, 'password': password, 'rememberMe': true},
      },
    );
    final result = data['login'] as Map<String, dynamic>? ?? const {};
    final errors = result['errors'] as List?;
    if (errors != null && errors.isNotEmpty) {
      throw LoginFailure((errors.first as Map<String, dynamic>)['message'] as String);
    }
    // Two-factor sign-in comes with the next step of Phase 0.
    if (result['twoFactorRequired'] != null) {
      throw const LoginFailure('Two-factor authentication is not available in the app yet.');
    }
    state = AsyncData(await _fetchCurrentUser());
  }

  /// Picks up a session created outside this controller (Microsoft sign-in in a web view).
  Future<void> refresh() async {
    state = AsyncData(await _fetchCurrentUser());
  }

  Future<void> signOut() async {
    try {
      await _api.graphql(_logoutMutation);
    } finally {
      await _api.clearSession();
      state = const AsyncData(null);
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, CurrentUser?>(AuthController.new);
