import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/config/fake_store_api_app_config.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/products_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/product/product_model.dart';
import 'package:reading_api_data_dart/data/models/product/rating_model.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/product/get_products_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product_providers_module.dart';
import 'package:reading_api_data_dart/test_config.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

class FakeProductsRemoteDataSource implements ProductsRemoteDataSource {
  FakeProductsRemoteDataSource({
    required this.productsResult,
    required this.productDetailResult,
    required this.createResult,
  });

  final HttpResult<List<ProductModel>> productsResult;
  final HttpResult<ProductModel> productDetailResult;
  final HttpResult<ProductModel> createResult;

  bool getProductsCalled = false;
  int? getByIdCalledWith;
  Map<String, dynamic>? createCalledWith;

  @override
  HttpResult<List<ProductModel>> getProducts() async {
    getProductsCalled = true;
    return productsResult;
  }

  @override
  HttpResult<ProductModel> getProductById(int productId) async {
    getByIdCalledWith = productId;
    return productDetailResult;
  }

  @override
  HttpResult<ProductModel> createProduct(Map<String, dynamic> product) async {
    createCalledWith = product;
    return createResult;
  }
}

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
  int? getByIdCalledWith;
  Map<String, dynamic>? createCalledWith;

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    getProductsCalled = true;
    return productsResult;
  }

  @override
  Future<Either<Failure, Product>> getProductById(int productId) async {
    getByIdCalledWith = productId;
    return productDetailResult;
  }

  @override
  Future<Either<Failure, Product>> createProduct(
    Map<String, dynamic> product,
  ) async {
    createCalledWith = product;
    return createResult;
  }
}

ProductModel _productModel({int id = 1}) => ProductModel(
      id: id,
      title: 'Product $id',
      price: 10.5,
      description: 'desc',
      category: 'cat',
      image: 'url',
      rating: RatingModel(rate: 4, count: 10),
    );

Product _product({int id = 1}) => Product(
      id: id,
      title: 'Product $id',
      price: 10.5,
      description: 'desc',
      category: 'cat',
      image: 'url',
    );

void main() {
  group('Products providers', () {
    setUpAll(() {
      FakeStoreApiAppConfig()
          .initialize(baseUrl: 'https://example.com', connectTimeout: 5);
    });

    test('repository provider should use remote datasource', () async {
      // Arrange
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(Right(_productModel(id: 3))),
        createResult: Future.value(Right(_productModel(id: 7))),
      );
      final container = ProviderContainer(
        overrides: [
          productsRemoteDataSourceProvider.overrideWithValue(remote),
        ],
      );

      // Act
      final repository = container.read(productsRepositoryProvider);
      final getProductsResult = await repository.getProducts();
      final getByIdResult = await repository.getProductById(3);
      final createResult = await repository.createProduct({'title': 'New'});

      // Assert
      expect(remote.getProductsCalled, isTrue);
      expect(remote.getByIdCalledWith, 3);
      expect(remote.createCalledWith?['title'], 'New');
      getProductsResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (products) => expect(products.single.id, 1),
      );
      getByIdResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 3),
      );
      createResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 7),
      );

      container.dispose();
    });

    test('usecase providers should use repository provider', () async {
      // Arrange
      final repository = FakeProductsRepository(
        productsResult: Right([_product()]),
        productDetailResult: Right(_product(id: 5)),
        createResult: Right(_product(id: 9)),
      );
      final container = ProviderContainer(
        overrides: [
          productsRepositoryProvider.overrideWithValue(repository),
        ],
      );

      // Act
      final getProducts = container.read(getProductsUseCaseProvider);
      final getById = container.read(getProductByIdUseCaseProvider);
      final create = container.read(createProductUseCaseProvider);

      final productsResult = await getProducts();
      final productByIdResult = await getById(5);
      final createResult = await create({'title': 'From usecase'});

      // Assert
      expect(repository.getProductsCalled, isTrue);
      expect(repository.getByIdCalledWith, 5);
      expect(repository.createCalledWith?['title'], 'From usecase');
      productsResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (products) => expect(products.single.id, 1),
      );
      productByIdResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 5),
      );
      createResult.fold(
        (failure) => fail('Expected success but got $failure'),
        (product) => expect(product.id, 9),
      );

      container.dispose();
    });

    test('default provider should create real datasource', () {
      // Arrange
      final container = ProviderContainer();

      // Act
      final dataSource = container.read(productsRemoteDataSourceProvider);

      // Assert
      expect(dataSource, isA<ProductsRemoteDataSource>());
      container.dispose();
    });

    test('productModuleContainer wires use cases with overrides', () {
      // Act
      final useCase = productModuleContainer.read(getProductsUseCaseProvider);

      // Assert
      expect(useCase, isA<GetProductsUseCase>());
    });
  });
}
