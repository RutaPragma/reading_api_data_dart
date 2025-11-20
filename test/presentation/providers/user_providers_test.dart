import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/datasources/user_remote_datasource.dart';
import 'package:reading_api_data_dart/data/models/user/address_model.dart';
import 'package:reading_api_data_dart/data/models/user/geolocation_model.dart';
import 'package:reading_api_data_dart/data/models/user/name_model.dart';
import 'package:reading_api_data_dart/data/models/user/user_model.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/address.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/geolocation.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/name.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/user.dart';
import 'package:reading_api_data_dart/domain/repositories/user_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/user/get_users_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/provider/user/user.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

class FakeUserRemoteDataSource implements UserRemoteDataSource {
  FakeUserRemoteDataSource(this.result);

  final HttpResult<List<UserModel>> result;
  bool called = false;

  @override
  HttpResult<List<UserModel>> getUser() async {
    called = true;
    return result;
  }
}

class FakeUserRepository implements UserRepository {
  FakeUserRepository(this.result);

  final Either<Failure, List<User>> result;
  bool called = false;

  @override
  Future<Either<Failure, List<User>>> getUsers() async {
    called = true;
    return result;
  }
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

User _user() => User(
      address: Address(
        geolocation: Geolocation(lat: '1.0', long: '2.0'),
        city: 'City',
        street: 'Street',
        number: 10,
        zipcode: '12345',
      ),
      id: 1,
      email: 'user@test.com',
      username: 'user',
      password: 'secret',
      name: Name(firstname: 'John', lastname: 'Doe'),
      phone: '+123456789',
    );

void main() {
  group('User providers', () {
    test('repository provider should use remote datasource', () async {
      // Arrange
      final remote = FakeUserRemoteDataSource(
        Future.value(Right([_userModel()])),
      );
      final container = ProviderContainer(
        overrides: [
          userRemoteDataSourceProvider.overrideWithValue(remote),
        ],
      );

      // Act
      final repository = container.read(usersRepositoryProvider);
      final result = await repository.getUsers();

      // Assert
      expect(remote.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (users) => expect(users.single.email, 'user@test.com'),
      );

      container.dispose();
    });

    test('usecase provider should use repository provider', () async {
      // Arrange
      final repository = FakeUserRepository(Right([_user()]));
      final container = ProviderContainer(
        overrides: [
          usersRepositoryProvider.overrideWithValue(repository),
        ],
      );

      // Act
      final usecase = container.read(getUserUseCaseProvider);
      final result = await usecase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (users) => expect(users.single.username, 'user'),
      );

      container.dispose();
    });

  });
}
