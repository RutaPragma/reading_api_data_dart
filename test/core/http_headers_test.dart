import 'package:reading_api_data_dart/core/network/http_headers.dart';
import 'package:test/test.dart';

void main() {
  group('HttpHeaders', () {
    test('should merge default and additional headers preserving overrides', () {
      // Arrange
      final additionalHeaders = {
        'Authorization': 'Bearer token',
        'Content-Type': 'text/plain',
      };

      // Act
      final headers = HttpHeaders.aditionalHeaders(additionalHeaders);

      // Assert
      expect(headers?['Accept'], 'application/json');
      expect(headers?['Authorization'], 'Bearer token');
      expect(headers?['Content-Type'], 'text/plain');
    });

    test('should return defaults when no additional headers are provided', () {
      // Arrange

      // Act
      final headers = HttpHeaders.aditionalHeaders(null);

      // Assert
      expect(headers, containsPair('Content-Type', 'application/json'));
      expect(headers, containsPair('Accept', 'application/json'));
      expect(headers, containsPair('Header-test', 'application/json'));
    });
  });
}
