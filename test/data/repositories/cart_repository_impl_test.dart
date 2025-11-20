import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/cart_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_model.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_product_model.dart';
import 'package:reading_api_data_dart/data/repositories/carts_repository_impl.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';
import 'package:test/test.dart';

class FakeCartRemoteDataSource implements CartRemoteDataSource {
  FakeCartRemoteDataSource(this.result);

  final HttpResult<List<CartModel>> result;

  @override
  HttpResult<List<CartModel>> getCarts() => result;
}

CartModel _cartModel() => CartModel(
      id: 1,
      userId: 2,
      date: DateTime.parse('2024-01-01T00:00:00.000Z'),
      products: const [CartProductModel(productId: 5, quantity: 3)],
    );

void main() {
  group('CartRepositoryImpl', () {
    test('should map CartModel to Cart entity on success', () async {
      // Arrange
      final remote = FakeCartRemoteDataSource(
        Future.value(Right([_cartModel()])),
      );
      final repository = CartRepositoryImpl(remote);

      // Act
      final result = await repository.getCarts();

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (entities) {
          expect(entities, isA<List<Cart>>());
          expect(entities.single.products.single.productId, 5);
        },
      );
    });

    test('should propagate failure from remote', () async {
      // Arrange
      const failure = NetworkFailure('network');
      final remote = FakeCartRemoteDataSource(
        Future.value(const Left(failure)),
      );
      final repository = CartRepositoryImpl(remote);

      // Act
      final result = await repository.getCarts();

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (entities) => fail('Expected failure but got $entities'),
      );
    });
  });
}
