import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/products_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/product/product_model.dart';
import 'package:reading_api_data_dart/data/models/product/rating_model.dart';
import 'package:reading_api_data_dart/data/repositories/products_repository_impl.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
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

  @override
  HttpResult<List<ProductModel>> getProducts() => productsResult;

  @override
  HttpResult<ProductModel> getProductById(int productId) => productDetailResult;

  @override
  HttpResult<ProductModel> createProduct(Map<String, dynamic> product) =>
      createResult;
}

ProductModel _productModel({int id = 1}) => ProductModel(
      id: id,
      title: 'Product $id',
      price: 10.5,
      description: 'Desc $id',
      category: 'category',
      image: 'url',
      rating: RatingModel(rate: 4.0, count: 10),
    );

void main() {
  group('ProductsRepositoryImpl', () {
    test('should map list of ProductModel to Product entities', () async {
      // Arrange
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(Right(_productModel())),
        createResult: Future.value(Right(_productModel())),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.getProducts();

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (entities) {
          expect(entities, isA<List<Product>>());
          expect(entities.single.id, 1);
          expect(entities.single.rating?.count, 10);
        },
      );
    });

    test('should propagate failure on getProducts', () async {
      // Arrange
      const failure = ServerFailure('error');
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(const Left(failure)),
        productDetailResult: Future.value(Right(_productModel())),
        createResult: Future.value(Right(_productModel())),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.getProducts();

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });

    test('should map ProductModel to Product on getProductById', () async {
      // Arrange
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(Right(_productModel(id: 5))),
        createResult: Future.value(Right(_productModel())),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.getProductById(5);

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (entity) => expect(entity.id, 5),
      );
    });

    test('should propagate failure on getProductById', () async {
      // Arrange
      const failure = NotFountFailure('not found');
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(const Left(failure)),
        createResult: Future.value(Right(_productModel())),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.getProductById(2);

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });

    test('should map ProductModel to Product on createProduct', () async {
      // Arrange
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(Right(_productModel())),
        createResult: Future.value(Right(_productModel(id: 9))),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.createProduct({'title': 'any'});

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (entity) => expect(entity.id, 9),
      );
    });

    test('should propagate failure on createProduct', () async {
      // Arrange
      const failure = NetworkFailure('cannot create');
      final remote = FakeProductsRemoteDataSource(
        productsResult: Future.value(Right([_productModel()])),
        productDetailResult: Future.value(Right(_productModel())),
        createResult: Future.value(const Left(failure)),
      );
      final repository = ProductsRepositoryImpl(remote);

      // Act
      final result = await repository.createProduct({'title': 'any'});

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
