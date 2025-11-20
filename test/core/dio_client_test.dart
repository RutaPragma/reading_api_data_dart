import 'package:dio/dio.dart';
import 'package:reading_api_data_dart/core/costants/defautl_error.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:test/test.dart';

class TestAdapter implements HttpClientAdapter {
  TestAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class ErrorAdapter implements HttpClientAdapter {
  ErrorAdapter(this.error);

  final Object error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future? cancelFuture,
  ) {
    return Future.error(error);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioClient', () {
    test('should return data on successful get', () async {
      // Arrange
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.httpClientAdapter = TestAdapter((options) {
        expect(options.path, '/products');
        return ResponseBody.fromString(
          '{"message":"ok"}',
          200,
          headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
        );
      });
      final client = DioClient(dio: dio);

      // Act
      final result = await client.get<Map<String, dynamic>>('/products');

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (data) => expect(data['message'], 'ok'),
      );
    });

    test('should map connection timeout to NetworkFailure', () async {
      // Arrange
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.httpClientAdapter = ErrorAdapter(
        DioException(
          requestOptions: RequestOptions(path: '/timeout'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      final client = DioClient(dio: dio);

      // Act
      final result = await client.get<Map<String, dynamic>>('/timeout');

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(failure.message, DefaultError.timeOut);
        },
        (_) => fail('Expected NetworkFailure'),
      );
    });

    test('should map server response error to ServerFailure', () async {
      // Arrange
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.httpClientAdapter = ErrorAdapter(
        DioException(
          requestOptions: RequestOptions(path: '/server'),
          response: Response(
            requestOptions: RequestOptions(path: '/server'),
            statusCode: 500,
            statusMessage: 'Server fail',
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      final client = DioClient(dio: dio);

      // Act
      final result = await client.get<Map<String, dynamic>>('/server');

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<ServerFailure>());
          expect(failure.code, 500);
          expect(failure.message, contains('Server fail'));
        },
        (_) => fail('Expected ServerFailure'),
      );
    });

    test('should map unexpected error to UnknownFailure', () async {
      // Arrange
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.httpClientAdapter = ErrorAdapter(Exception('boom'));
      final client = DioClient(dio: dio);

      // Act
      final result = await client.post<Map<String, dynamic>>('/any');

      // Assert
      result.fold(
        (failure) => expect(failure, isA<UnknownFailure>()),
        (_) => fail('Expected UnknownFailure'),
      );
    });
  });
}
