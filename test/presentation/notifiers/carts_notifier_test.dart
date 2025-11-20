import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart_product.dart';
import 'package:reading_api_data_dart/domain/repositories/cart_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/cart/get_carts_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/notifier/carts_notifier.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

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

Cart _cart({int id = 1}) => Cart(
      id: id,
      userId: 10,
      date: DateTime.parse('2024-01-01T00:00:00.000Z'),
      products: [CartProduct(productId: 3, quantity: 2)],
    );

void main() {
  group('CartsNotifier', () {
    test('loadAllCarts should emit data when usecase succeeds', () async {
      // Arrange
      final repository = FakeCartRepository(Right([_cart()]));
      final notifier = CartsNotifier(getCarts: GetCartsUseCase(repository));

      // Act
      final result = await notifier.loadAllCarts();

      // Assert
      expect(repository.called, isTrue);
      expect(result, isNotNull);
      expect(notifier.state, isA<AsyncData<List<Cart>>>());
      expect(notifier.state.value?.single.id, 1);
    });

    test('loadAllCarts should emit error when usecase fails', () async {
      // Arrange
      const failure = NetworkFailure('network');
      final repository = FakeCartRepository(const Left(failure));
      final notifier = CartsNotifier(getCarts: GetCartsUseCase(repository));

      // Act
      final result = await notifier.loadAllCarts();

      // Assert
      expect(repository.called, isTrue);
      expect(result, isNull);
      expect(notifier.state, isA<AsyncError<List<Cart>>>());
      expect((notifier.state as AsyncError<List<Cart>>).error, failure);
    });
  });
}
