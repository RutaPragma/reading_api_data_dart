import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/product/create_product_usecase.dart';
import 'package:test/test.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository({required this.result});

  final Either<Failure, Product> result;
  Map<String, dynamic>? receivedPayload;

  @override
  Future<Either<Failure, Product>> createProduct(
    Map<String, dynamic> product,
  ) async {
    receivedPayload = product;
    return result;
  }

  @override
  Future<Either<Failure, List<Product>>> getProducts() {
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
  group('CreateProductUseCase', () {
    test('should create product via repository', () async {
      // Arrange
      final productPayload = {'title': 'New Product'};
      final repository = FakeProductsRepository(result: Right(_product(id: 9)));
      final useCase = CreateProductUseCase(repository);

      // Act
      final result = await useCase(productPayload);

      // Assert
      expect(repository.receivedPayload, productPayload);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 9),
      );
    });

    test('should propagate failure from repository', () async {
      // Arrange
      const failure = ServerFailure('cannot create');
      final repository = FakeProductsRepository(result: const Left(failure));
      final useCase = CreateProductUseCase(repository);

      // Act
      final result = await useCase({'title': 'Bad'});

      // Assert
      expect(repository.receivedPayload?['title'], 'Bad');
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
