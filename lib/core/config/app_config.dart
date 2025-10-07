import 'package:dotenv/dotenv.dart';

class AppConfig {
  static final AppConfig _instance = AppConfig._internal();

  factory AppConfig() => _instance;

  AppConfig._internal();

  late final String baseUrl;
  late final String connectTimeout;

  void initialize({String envFile = '.env'}) {
    final env = DotEnv(includePlatformEnvironment: true)..load();
    baseUrl = env['API_BASE_URL'] ?? '';
    connectTimeout = env['CONNECTION_TIME_OUT'] ?? '';
  }
}
