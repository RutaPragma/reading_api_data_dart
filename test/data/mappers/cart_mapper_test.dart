import 'package:reading_api_data_dart/data/mappers/cart/cart_mapper.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_model.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_product_model.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';
import 'package:test/test.dart';

void main() {
  group('CartMapper', () {
    test('should map map to CartModel with products', () {
      // Arrange
      final map = <String, dynamic>{
        'id': 5,
        'userId': 99,
        'date': '2024-08-22T12:00:00.000Z',
        'products': [
          {'productId': 1, 'quantity': 2},
          {'productId': 3, 'quantity': 1},
        ],
      };

      // Act
      final model = CartMapper.fromMap(map);

      // Assert
      expect(model.id, 5);
      expect(model.userId, 99);
      expect(model.date, DateTime.parse('2024-08-22T12:00:00.000Z'));
      expect(model.products, hasLength(2));
      expect(model.products.first.productId, 1);
    });

    test('should map CartModel to entity', () {
      // Arrange
      final cartModel = CartModel(
        id: 8,
        userId: 4,
        date: DateTime.parse('2024-10-10T10:00:00.000Z'),
        products: const [
          CartProductModel(productId: 10, quantity: 3),
        ],
      );

      // Act
      final cart = CartMapper.toEntity(cartModel);

      // Assert
      expect(cart.id, 8);
      expect(cart.userId, 4);
      expect(cart.products.single.productId, 10);
      expect(cart.products.single.quantity, 3);
    });

    test('should map CartModel to map with ISO date', () {
      // Arrange
      final date = DateTime.parse('2024-09-01T00:00:00.000Z');
      final cartModel = CartModel(
        id: 1,
        userId: 2,
        date: date,
        products: const [
          CartProductModel(productId: 7, quantity: 5),
        ],
      );

      // Act
      final map = CartMapper.toMap(cartModel);

      // Assert
      expect(map['date'], date.toIso8601String());
      expect(map['products'], [
        {'productId': 7, 'quantity': 5},
      ]);
    });
  });
}
