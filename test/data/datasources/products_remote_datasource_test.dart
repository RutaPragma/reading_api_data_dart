import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/products_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/product/product_model.dart';
import 'package:test/test.dart';

class FakeHttpClient implements HttpClient {
  FakeHttpClient({this.getHandler, this.postHandler});

  final Future<Either<Failure, dynamic>> Function(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? aditionalHeaders,
  })? getHandler;

  final Future<Either<Failure, dynamic>> Function(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? aditionalHeaders,
  })? postHandler;

  String? lastPath;
  Map<String, dynamic>? lastData;
  Map<String, dynamic>? lastHeaders;

  @override
  HttpResult<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? aditionalHeaders,
  }) async {
    lastPath = path;
    lastHeaders = aditionalHeaders;
    final result = await getHandler!(
      path,
      queryParameters: queryParameters,
      aditionalHeaders: aditionalHeaders,
    );
    return result.map((data) => data as T);
  }

  @override
  HttpResult<T> post<T>(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? aditionalHeaders,
  }) async {
    lastPath = path;
    lastData = data;
    lastHeaders = aditionalHeaders;
    final result = await postHandler!(
      path,
      data: data,
      aditionalHeaders: aditionalHeaders,
    );
    return result.map((body) => body as T);
  }

  @override
  HttpResult<T> delete<T>(String path,
      {Map<String, dynamic>? data, Map<String, dynamic>? aditionalHeaders}) {
    throw UnimplementedError();
  }

  @override
  HttpResult<T> put<T>(String path,
      {Map<String, dynamic>? data, Map<String, dynamic>? aditionalHeaders}) {
    throw UnimplementedError();
  }
}

Map<String, dynamic> _productMap({int id = 1}) => <String, dynamic>{
      'id': id,
      'title': 'Product $id',
      'price': 10.5,
      'description': 'Description',
      'category': 'category',
      'image': 'https://example.com/$id.png',
      'rating': {'rate': 4.0, 'count': 10},
    };

void main() {
  group('ProductsRemoteDataSourceImpl', () {
    test('getProducts should return list of ProductModel on success', () async {
      // Arrange
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([_productMap()]);
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getProducts();

      // Assert
      expect(client.lastPath, '/products');
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (models) {
          expect(models, isA<List<ProductModel>>());
          expect(models.single.id, 1);
        },
      );
    });

    test('getProducts should return UnknownFailure on parse error', () async {
      // Arrange
      final badMap = Map<String, dynamic>.from(_productMap())..['price'] = 'x';
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([badMap]);
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getProducts();

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<UnknownFailure>());
          expect(failure.message, contains('Error parseando productos'));
        },
        (models) => fail('Expected failure but got $models'),
      );
    });

    test('getProductById should return ProductModel on success', () async {
      // Arrange
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right(_productMap(id: 3));
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getProductById(3);

      // Assert
      expect(client.lastPath, '/products/3');
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (model) => expect(model.id, 3),
      );
    });

    test('getProductById should wrap failure as NotFountFailure', () async {
      // Arrange
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return const Left(ServerFailure('not found'));
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getProductById(1);

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<NotFountFailure>());
          expect(failure.message, contains('not found'));
        },
        (model) => fail('Expected failure but got $model'),
      );
    });

    test('getProductById should return UnknownFailure on parse error', () async {
      // Arrange
      final badMap = Map<String, dynamic>.from(_productMap())..remove('title');
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right(badMap);
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getProductById(2);

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<UnknownFailure>());
          expect(failure.message, contains('Error parseando producto'));
        },
        (model) => fail('Expected failure but got $model'),
      );
    });

    test('createProduct should return ProductModel on success', () async {
      // Arrange
      final payload = _productMap(id: 11);
      final client = FakeHttpClient(
        postHandler: (path, {data, aditionalHeaders}) async {
          return Right(_productMap(id: 11));
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.createProduct(payload);

      // Assert
      expect(client.lastPath, '/products');
      expect(client.lastData, payload);
      expect(client.lastHeaders?['AditionalHeader-test'], 'application/json');
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (model) => expect(model.id, 11),
      );
    });

    test('createProduct should wrap failure as NetworkFailure', () async {
      // Arrange
      final client = FakeHttpClient(
        postHandler: (path, {data, aditionalHeaders}) async {
          return const Left(ServerFailure('server down'));
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.createProduct(_productMap());

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(failure.message, contains('server down'));
        },
        (model) => fail('Expected failure but got $model'),
      );
    });

    test('createProduct should return UnknownFailure on parse error', () async {
      // Arrange
      final badResponse = Map<String, dynamic>.from(_productMap())
        ..['price'] = 'invalid';
      final client = FakeHttpClient(
        postHandler: (path, {data, aditionalHeaders}) async {
          return Right(badResponse);
        },
      );
      final dataSource = ProductsRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.createProduct(_productMap());

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<UnknownFailure>());
          expect(failure.message, contains('Error parseando producto'));
        },
        (model) => fail('Expected failure but got $model'),
      );
    });
  });
}
