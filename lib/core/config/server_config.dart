/// The Student Hub server this build talks to, set at build time:
/// `flutter run --dart-define=SERVER_URL=https://studenthub.example`.
abstract final class ServerConfig {
  static const url = String.fromEnvironment('SERVER_URL');

  static bool get isSet => url.isNotEmpty;
}
