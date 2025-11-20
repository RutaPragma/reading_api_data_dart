import 'package:reading_api_data_dart/data/mappers/product/rating_mapper.dart';
import 'package:reading_api_data_dart/data/models/product/rating_model.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/rating.dart';
import 'package:test/test.dart';

void main() {
  group('RatingMapper', () {
    test('should map map to RatingModel', () {
      // Arrange
      final map = <String, dynamic>{'rate': 3.7, 'count': 15};

      // Act
      final model = RatingMapper.fromMap(map);

      // Assert
      expect(model.rate, 3.7);
      expect(model.count, 15);
    });

    test('should map RatingModel to map', () {
      // Arrange
      final model = RatingModel(rate: 4.2, count: 30);

      // Act
      final map = RatingMapper.toMap(model);

      // Assert
      expect(map, containsPair('rate', 4.2));
      expect(map, containsPair('count', 30));
    });

    test('should map RatingModel to entity', () {
      // Arrange
      final model = RatingModel(rate: 5, count: 1);

      // Act
      final entity = RatingMapper.toEntity(model);

      // Assert
      expect(entity.rate, 5);
      expect(entity.count, 1);
    });
  });
}
