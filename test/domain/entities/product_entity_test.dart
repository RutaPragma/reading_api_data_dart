import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/rating.dart';
import 'package:test/test.dart';

void main() {
  group('Product entity', () {
    test('toString should include all fields', () {
      // Arrange
      final product = Product(
        id: 1,
        title: 'title',
        price: 9.9,
        description: 'desc',
        category: 'cat',
        image: 'img',
        rating: Rating(rate: 4.5, count: 7),
      );

      // Act
      final stringified = product.toString();

      // Assert
      expect(stringified, contains('"id": 1'));
      expect(stringified, contains('"title": "title"'));
      expect(stringified, contains('"rating":'));
    });

    test('toMap should return expected map', () {
      // Arrange
      final product = Product(
        id: 2,
        title: 'keyboard',
        price: 12.5,
        description: 'desc',
        category: 'tech',
        image: 'img',
        rating: Rating(rate: 3.5, count: 5),
      );

      // Act
      final map = Product.toMap(product);

      // Assert
      expect(map['id'], 2);
      expect(map['rating'], product.rating?.rate);
      expect(map['imageUrl'], 'img');
    });
  });
}
