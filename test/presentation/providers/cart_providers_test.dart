import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/config/fake_store_api_app_config.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/cart_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_model.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_product_model.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart_product.dart';
import 'package:reading_api_data_dart/domain/repositories/cart_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/cart/get_carts_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/provider/cart/cart.dart';
import 'package:reading_api_data_dart/presentation/state/provider/cart/cart_providers_module.dart';
import 'package:reading_api_data_dart/test_config.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

class FakeCartRemoteDataSource implements CartRemoteDataSource {
  FakeCartRemoteDataSource(this.result);

  final HttpResult<List<CartModel>> result;
  bool called = false;

  @override
  HttpResult<List<CartModel>> getCarts() async {
    called = true;
    return result;
  }
}

class FakeCartRepository implements CartRepository {
  FakeCartRepository(this.result);

  final Either<Failure, List<Cart>> result;
  bool called = false;

  @override
  Future<Either<Failure, List<Cart>>> getCarts() async {
    called = true;
    return result;
  }
}

CartModel _cartModel() => CartModel(
      id: 1,
      userId: 2,
      date: DateTime.parse('2024-01-01T00:00:00.000Z'),
      products: const [CartProductModel(productId: 3, quantity: 4)],
    );

Cart _cart() => Cart(
      id: 1,
      userId: 2,
      date: DateTime.parse('2024-01-01T00:00:00.000Z'),
      products: [CartProduct(productId: 3, quantity: 4)],
    );

void main() {
  group('Cart providers', () {
    setUpAll(() {
      FakeStoreApiAppConfig()
          .initialize(baseUrl: 'https://example.com', connectTimeout: 5);
    });

    test('repository provider should use remote datasource', () async {
      // Arrange
      final remote = FakeCartRemoteDataSource(
        Future.value(Right([_cartModel()])),
      );
      final container = ProviderContainer(
        overrides: [
          cartRemoteDataSourceProvider.overrideWithValue(remote),
        ],
      );

      // Act
      final repository = container.read(cartRepositoryProvider);
      final result = await repository.getCarts();

      // Assert
      expect(remote.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (carts) => expect(carts.single.products.single.productId, 3),
      );

      container.dispose();
    });

    test('usecase provider should use repository provider', () async {
      // Arrange
      final repository = FakeCartRepository(Right([_cart()]));
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(repository),
        ],
      );

      // Act
      final usecase = container.read(getCartUseCaseProvider);
      final result = await usecase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (carts) => expect(carts.single.userId, 2),
      );

      container.dispose();
    });

    test('default provider should create real datasource', () {
      // Arrange
      final container = ProviderContainer();

      // Act
      final dataSource = container.read(cartRemoteDataSourceProvider);

      // Assert
      expect(dataSource, isA<CartRemoteDataSource>());
      container.dispose();
    });

    test('cartModuleContainer wires use case with overrides', () {
      // Act
      final usecase = cartModuleContainer.read(getCartUseCaseProvider);

      // Assert
      expect(usecase, isA<GetCartsUseCase>());
    });
  });
}
