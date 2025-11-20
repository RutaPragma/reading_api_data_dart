import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/cart_remote_datasource.dart';
import 'package:reading_api_data_dart/data/mappers/cart/cart_mapper.dart';
import 'package:reading_api_data_dart/data/models/cart/cart_model.dart';
import 'package:test/test.dart';

class FakeHttpClient implements HttpClient {
  FakeHttpClient({required this.getHandler});

  final Future<Either<Failure, dynamic>> Function(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? aditionalHeaders,
  }) getHandler;

  String? lastPath;

  @override
  HttpResult<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? aditionalHeaders,
  }) async {
    lastPath = path;
    final result = await getHandler(
      path,
      queryParameters: queryParameters,
      aditionalHeaders: aditionalHeaders,
    );
    return result.map((data) => data as T);
  }

  @override
  HttpResult<T> delete<T>(String path,
      {Map<String, dynamic>? data, Map<String, dynamic>? aditionalHeaders}) {
    throw UnimplementedError();
  }

  @override
  HttpResult<T> post<T>(String path,
      {Map<String, dynamic>? data, Map<String, dynamic>? aditionalHeaders}) {
    throw UnimplementedError();
  }

  @override
  HttpResult<T> put<T>(String path,
      {Map<String, dynamic>? data, Map<String, dynamic>? aditionalHeaders}) {
    throw UnimplementedError();
  }
}

Map<String, dynamic> _cartMap() => <String, dynamic>{
      'id': 1,
      'userId': 2,
      'date': '2024-01-01T00:00:00.000Z',
      'products': [
        {'productId': 5, 'quantity': 3},
      ],
    };

void main() {
  group('CartRemoteDataSourceImpl', () {
    test('should return list of CartModel when HttpClient succeeds', () async {
      // Arrange
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([_cartMap()]);
        },
      );
      final dataSource = CartRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getCarts();

      // Assert
      expect(client.lastPath, '/carts');
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (models) {
          expect(models, isA<List<CartModel>>());
          expect(models.single.id, 1);
          expect(models.single.products.single.productId, 5);
        },
      );
    });

    test('should propagate failure when HttpClient fails', () async {
      // Arrange
      const failure = NetworkFailure('network down');
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return const Left(failure);
        },
      );
      final dataSource = CartRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getCarts();

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (models) => fail('Expected failure but got $models'),
      );
    });

    test('should return UnknownFailure when parsing fails', () async {
      // Arrange
      final badMap = Map<String, dynamic>.from(_cartMap())
        ..['date'] = 'invalid-date';
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([badMap]);
        },
      );
      final dataSource = CartRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getCarts();

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<UnknownFailure>());
          expect(failure.message, contains('Error parseando usuarios'));
        },
        (models) => fail('Expected parsing failure but got $models'),
      );
    });
  });
}
