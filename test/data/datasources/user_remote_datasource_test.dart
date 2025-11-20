import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/user_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/user/user_model.dart';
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

Map<String, dynamic> _userMap() => <String, dynamic>{
      'id': 1,
      'address': {
        'geolocation': {'lat': '1.0', 'long': '2.0'},
        'city': 'City',
        'street': 'Street',
        'number': 10,
        'zipcode': '12345',
      },
      'email': 'user@test.com',
      'username': 'user',
      'password': 'secret',
      'name': {'firstname': 'John', 'lastname': 'Doe'},
      'phone': '+123456789',
    };

void main() {
  group('UserRemoteDataSourceImpl', () {
    test('should return list of UserModel when HttpClient succeeds', () async {
      // Arrange
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([_userMap()]);
        },
      );
      final dataSource = UserRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getUser();

      // Assert
      expect(client.lastPath, '/users');
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (models) {
          expect(models, isA<List<UserModel>>());
          expect(models.single.id, 1);
          expect(models.single.address.city, 'City');
        },
      );
    });

    test('should propagate failure when HttpClient fails', () async {
      // Arrange
      const failure = UnknownFailure('boom');
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return const Left(failure);
        },
      );
      final dataSource = UserRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getUser();

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (models) => fail('Expected failure but got $models'),
      );
    });

    test('should return UnknownFailure when parsing fails', () async {
      // Arrange
      final badMap = Map<String, dynamic>.from(_userMap())..remove('address');
      final client = FakeHttpClient(
        getHandler: (path, {queryParameters, aditionalHeaders}) async {
          return Right([badMap]);
        },
      );
      final dataSource = UserRemoteDataSourceImpl(client);

      // Act
      final result = await dataSource.getUser();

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
