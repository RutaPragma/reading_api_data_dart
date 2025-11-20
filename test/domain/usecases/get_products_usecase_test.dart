import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/product/get_products_usecase.dart';
import 'package:test/test.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository({required this.result});

  final Either<Failure, List<Product>> result;
  bool called = false;

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    called = true;
    return result;
  }

  @override
  Future<Either<Failure, Product>> createProduct(
    Map<String, dynamic> product,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Product>> getProductById(int productId) {
    throw UnimplementedError();
  }
}

Product _product({int id = 1}) => Product(
      id: id,
      title: 'title',
      price: 10,
      description: 'desc',
      category: 'cat',
      image: 'url',
    );

void main() {
  group('GetProductsUseCase', () {
    test('should return products from repository', () async {
      // Arrange
      final repository = FakeProductsRepository(result: Right([_product()]));
      final useCase = GetProductsUseCase(repository);

      // Act
      final result = await useCase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (products) => expect(products.single.id, 1),
      );
    });

    test('should propagate failure from repository', () async {
      // Arrange
      const failure = ServerFailure('error');
      final repository = FakeProductsRepository(result: const Left(failure));
      final useCase = GetProductsUseCase(repository);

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
