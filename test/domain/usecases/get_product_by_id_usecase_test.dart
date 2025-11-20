import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/product/get_product_by_id_usecase.dart';
import 'package:test/test.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository({required this.result});

  final Either<Failure, Product> result;
  int? receivedId;

  @override
  Future<Either<Failure, Product>> getProductById(int productId) async {
    receivedId = productId;
    return result;
  }

  @override
  Future<Either<Failure, List<Product>>> getProducts() {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Product>> createProduct(
    Map<String, dynamic> product,
  ) {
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
  group('GetProductByIdUseCase', () {
    test('should return product by id on success', () async {
      // Arrange
      final repository = FakeProductsRepository(result: Right(_product(id: 5)));
      final useCase = GetProductByIdUseCase(repository);

      // Act
      final result = await useCase(5);

      // Assert
      expect(repository.receivedId, 5);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 5),
      );
    });

    test('should propagate failure from repository', () async {
      // Arrange
      const failure = NotFountFailure('not found');
      final repository = FakeProductsRepository(result: const Left(failure));
      final useCase = GetProductByIdUseCase(repository);

      // Act
      final result = await useCase(2);

      // Assert
      expect(repository.receivedId, 2);
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
