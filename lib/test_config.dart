import 'package:reading_api_data_dart/core/config/fake_store_api_app_config.dart';

/// Initializes shared config for tests that construct `DioClient` without app bootstrap.
final _configInitializer = FakeStoreApiAppConfig()
  ..initialize(baseUrl: 'https://example.com', connectTimeout: 5);
