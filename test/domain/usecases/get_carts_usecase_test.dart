import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart_product.dart';
import 'package:reading_api_data_dart/domain/repositories/cart_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/cart/get_carts_usecase.dart';
import 'package:test/test.dart';

class FakeCartRepository implements CartRepository {
  FakeCartRepository({required this.result});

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
  group('GetCartsUseCase', () {
    test('should return carts from repository', () async {
      // Arrange
      final repository = FakeCartRepository(result: Right([_cart()]));
      final useCase = GetCartsUseCase(repository);

      // Act
      final result = await useCase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (carts) => expect(carts.single.id, 1),
      );
    });

    test('should propagate failure from repository', () async {
      // Arrange
      const failure = NetworkFailure('network');
      final repository = FakeCartRepository(result: const Left(failure));
      final useCase = GetCartsUseCase(repository);

      // Act
      final result = await useCase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
