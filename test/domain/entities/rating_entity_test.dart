import 'package:reading_api_data_dart/domain/entities/product_entities/rating.dart';
import 'package:test/test.dart';

void main() {
  group('Rating entity', () {
    test('toString should display rate and count', () {
      // Arrange
      final rating = Rating(rate: 4.2, count: 10);

      // Act
      final stringified = rating.toString();

      // Assert
      expect(stringified, contains('"rate": 4.2'));
      expect(stringified, contains('"count": 10'));
    });

    test('toMap should include nullable values safely', () {
      // Arrange
      final rating = Rating(rate: 1.5, count: 2);

      // Act
      final map = Rating.toMap(rating);

      // Assert
      expect(map['rate'], 1.5);
      expect(map['count'], 2);
    });
  });
}
