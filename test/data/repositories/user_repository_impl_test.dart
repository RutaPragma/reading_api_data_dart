import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/user_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/user/address_model.dart';
import 'package:reading_api_data_dart/data/models/user/geolocation_model.dart';
import 'package:reading_api_data_dart/data/models/user/name_model.dart';
import 'package:reading_api_data_dart/data/models/user/user_model.dart';
import 'package:reading_api_data_dart/data/repositories/users_repository_impl.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/user.dart';
import 'package:test/test.dart';

class FakeUserRemoteDataSource implements UserRemoteDataSource {
  FakeUserRemoteDataSource(this.result);

  final HttpResult<List<UserModel>> result;

  @override
  HttpResult<List<UserModel>> getUser() => result;
}

UserModel _userModel() => UserModel(
      address: AddressModel(
        geolocation: GeolocationModel(lat: '1.0', long: '2.0'),
        city: 'City',
        street: 'Street',
        number: 10,
        zipcode: '12345',
      ),
      id: 1,
      email: 'user@test.com',
      username: 'user',
      password: 'secret',
      name: NameModel(firstname: 'John', lastname: 'Doe'),
      phone: '+123456789',
    );

void main() {
  group('UserRepositoryImpl', () {
    test('should map UserModel to User entity on success', () async {
      // Arrange
      final repository = UserRepositoryImpl(
        FakeUserRemoteDataSource(Future.value(Right([_userModel()]))),
      );

      // Act
      final result = await repository.getUsers();

      // Assert
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (entities) {
          expect(entities, isA<List<User>>());
          expect(entities.single.email, 'user@test.com');
          expect(entities.single.address.city, 'City');
        },
      );
    });

    test('should propagate failure from remote', () async {
      // Arrange
      const failure = UnknownFailure('error');
      final repository = UserRepositoryImpl(
        FakeUserRemoteDataSource(Future.value(const Left(failure))),
      );

      // Act
      final result = await repository.getUsers();

      // Assert
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
