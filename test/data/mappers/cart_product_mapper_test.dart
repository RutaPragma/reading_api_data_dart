import 'package:reading_api_data_dart/data/mappers/cart/cart_product_mapper.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_product_model.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart_product.dart';
import 'package:test/test.dart';

void main() {
  group('CartProductMapper', () {
    test('should map map to CartProductModel', () {
      // Arrange
      final map = <String, dynamic>{'productId': 10, 'quantity': 2};

      // Act
      final model = CartProductMapper.fromMap(map);

      // Assert
      expect(model.productId, 10);
      expect(model.quantity, 2);
    });

    test('should map CartProductModel to map', () {
      // Arrange
      const model = CartProductModel(productId: 3, quantity: 5);

      // Act
      final map = CartProductMapper.toMap(model);

      // Assert
      expect(map, containsPair('productId', 3));
      expect(map, containsPair('quantity', 5));
    });

    test('should map CartProductModel to entity', () {
      // Arrange
      const model = CartProductModel(productId: 1, quantity: 4);

      // Act
      final entity = CartProductMapper.toEntity(model);

      // Assert
      expect(entity.productId, 1);
      expect(entity.quantity, 4);
    });
  });
}
