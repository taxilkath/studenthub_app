/// The Student Hub server this build talks to. Production unless a build says otherwise:
/// `flutter run --dart-define=SERVER_URL=https://test-server.example`.
abstract final class ServerConfig {
  static const url = String.fromEnvironment('SERVER_URL', defaultValue: 'https://ticket.studenthub.ac');

  static bool get isSet => url.isNotEmpty;
}
