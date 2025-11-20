import 'package:reading_api_data_dart/data/mappers/product/product_mapper.dart';
import 'package:reading_api_data_dart/data/mappers/product/rating_mapper.dart';
import 'package:reading_api_data_dart/data/models/product/product_model.dart';
import 'package:reading_api_data_dart/data/models/product/rating_model.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:test/test.dart';

void main() {
  group('ProductMapper', () {
    test('should map map to ProductModel with rating', () {
      // Arrange
      final map = <String, dynamic>{
        'id': 1,
        'title': 'Test product',
        'price': 9.5,
        'description': 'A premium product',
        'category': 'electronics',
        'image': 'https://example.com/image.png',
        'rating': {'rate': 4.5, 'count': 12},
      };

      // Act
      final model = ProductMapper.fromMap(map);

      // Assert
      expect(model.id, 1);
      expect(model.price, 9.5);
      expect(model.rating, isNotNull);
      expect(model.rating?.count, 12);
    });

    test('should map ProductModel to entity with default rating values', () {
      // Arrange
      final model = ProductModel(
        id: 7,
        title: 'Mouse',
        price: 15.99,
        description: 'Gaming mouse',
        category: 'tech',
        image: 'https://example.com/mouse.png',
      );

      // Act
      final entity = ProductMapper.toEntity(model);

      // Assert
      expect(entity.id, 7);
      expect(entity.rating?.rate, 0);
      expect(entity.rating?.count, 0);
    });

    test('should map ProductModel to map using RatingMapper', () {
      // Arrange
      final model = ProductModel(
        id: 2,
        title: 'Keyboard',
        price: 20,
        description: 'Mechanical keyboard',
        category: 'tech',
        image: 'https://example.com/kb.png',
        rating: RatingModel(rate: 4.2, count: 30),
      );

      // Act
      final map = ProductMapper.toMap(model);

      // Assert
      expect(map['id'], 2);
      expect(map['rating'], RatingMapper.toMap(model.rating));
      expect(map['price'], 20);
    });
  });
}
