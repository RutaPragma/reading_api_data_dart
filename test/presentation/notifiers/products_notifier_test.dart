import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/rating.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/product/create_product_usecase.dart';
import 'package:reading_api_data_dart/domain/usecases/product/get_product_by_id_usecase.dart';
import 'package:reading_api_data_dart/domain/usecases/product/get_products_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/notifier/notifier.dart';
import 'package:test/test.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository({
    required this.productsResult,
    required this.productDetailResult,
    required this.createResult,
  });

  final Either<Failure, List<Product>> productsResult;
  final Either<Failure, Product> productDetailResult;
  final Either<Failure, Product> createResult;

  bool getProductsCalled = false;
  int? receivedId;
  Map<String, dynamic>? receivedPayload;

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    getProductsCalled = true;
    return productsResult;
  }

  @override
  Future<Either<Failure, Product>> getProductById(int productId) async {
    receivedId = productId;
    return productDetailResult;
  }

  @override
  Future<Either<Failure, Product>> createProduct(
    Map<String, dynamic> product,
  ) async {
    receivedPayload = product;
    return createResult;
  }
}

Product _product({int id = 1}) => Product(
      id: id,
      title: 'Product $id',
      price: 10.5,
      description: 'Description $id',
      category: 'category',
      image: 'url',
      rating: Rating(rate: 4, count: 10),
    );

void main() {
  group('ProductsNotifier', () {
    test('loadAllProducts should emit ProductsListLoaded on success', () async {
      // Arrange
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: Right(_product()),
        createResult: Right(_product()),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      final result = await notifier.loadAllProducts();

      // Assert
      expect(repository.getProductsCalled, isTrue);
      expect(result, isNotNull);
      expect(notifier.state, isA<ProductsListLoaded>());
      expect((notifier.state as ProductsListLoaded).products.single.id, 1);
    });

    test('loadAllProducts should emit ProductsError on failure', () async {
      // Arrange
      const failure = ServerFailure('error');
      final repository = FakeProductsRepository(
        productsResult: const Left(failure),
        productDetailResult: Right(_product()),
        createResult: Right(_product()),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      final result = await notifier.loadAllProducts();

      // Assert
      expect(repository.getProductsCalled, isTrue);
      expect(result, isNull);
      expect(notifier.state, isA<ProductsError>());
      expect((notifier.state as ProductsError).message, failure.message);
    });

    test('loadProductById should emit ProductDetailLoaded on success',
        () async {
      // Arrange
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: Right(_product(id: 5)),
        createResult: Right(_product()),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      final result = await notifier.loadProductById(5);

      // Assert
      expect(repository.receivedId, 5);
      expect(result, isNotNull);
      expect(notifier.state, isA<ProductDetailLoaded>());
      expect((notifier.state as ProductDetailLoaded).product.id, 5);
    });

    test('loadProductById should emit ProductsError on failure', () async {
      // Arrange
      const failure = NotFountFailure('not found');
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: const Left(failure),
        createResult: Right(_product()),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      final result = await notifier.loadProductById(3);

      // Assert
      expect(repository.receivedId, 3);
      expect(result, isNull);
      expect(notifier.state, isA<ProductsError>());
      expect((notifier.state as ProductsError).message, failure.message);
    });

    test('createProduct should emit ProductDetailLoaded on success', () async {
      // Arrange
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: Right(_product()),
        createResult: Right(_product(id: 9)),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      await notifier.createProduct('Nuevo', productId: 9);

      // Assert
      expect(repository.receivedPayload?['title'], 'Nuevo');
      expect(notifier.state, isA<ProductDetailLoaded>());
      expect((notifier.state as ProductDetailLoaded).product.id, 9);
    });

    test('createProduct should emit ProductsError on failure', () async {
      // Arrange
      const failure = ServerFailure('cannot create');
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: Right(_product()),
        createResult: const Left(failure),
      );
      final notifier = ProductsNotifier(
        getProducts: GetProductsUseCase(repository),
        getProductById: GetProductByIdUseCase(repository),
        createProduct: CreateProductUseCase(repository),
      );

      // Act
      await notifier.createProduct('Nuevo');

      // Assert
      expect(repository.receivedPayload?['title'], 'Nuevo');
      expect(notifier.state, isA<ProductsError>());
      expect((notifier.state as ProductsError).message, failure.message);
    });
  });
}
