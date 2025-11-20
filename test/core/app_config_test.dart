import 'package:reading_api_data_dart/core/config/fake_store_api_app_config.dart';
import 'package:test/test.dart';

void main() {
  group('FakeStoreApiAppConfig', () {
    test('should behave as singleton and store values after initialize', () {
      // Arrange
      final config1 = FakeStoreApiAppConfig();
      final config2 = FakeStoreApiAppConfig();

      // Act
      config1.initialize(baseUrl: 'https://api.test', connectTimeout: 15);

      // Assert
      expect(identical(config1, config2), isTrue);
      expect(config2.baseUrl, 'https://api.test');
      expect(config2.connectTimeout, 15);
    });
  });
}
