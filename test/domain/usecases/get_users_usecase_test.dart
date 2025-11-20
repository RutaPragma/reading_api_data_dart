import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/address.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/geolocation.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/name.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/user.dart';
import 'package:reading_api_data_dart/domain/repositories/user_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/user/get_users_usecase.dart';
import 'package:test/test.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({required this.result});

  final Either<Failure, List<User>> result;
  bool called = false;

  @override
  Future<Either<Failure, List<User>>> getUsers() async {
    called = true;
    return result;
  }
}

User _user({int id = 1}) => User(
      address: Address(
        geolocation: Geolocation(lat: '1.0', long: '2.0'),
        city: 'City',
        street: 'Street',
        number: 10,
        zipcode: '12345',
      ),
      id: id,
      email: 'user$id@test.com',
      username: 'user$id',
      password: 'secret',
      name: Name(firstname: 'John', lastname: 'Doe'),
      phone: '+123456789',
    );

void main() {
  group('GetUsersUseCase', () {
    test('should return users from repository', () async {
      // Arrange
      final repository = FakeUserRepository(result: Right([_user()]));
      final useCase = GetUsersUseCase(repository);

      // Act
      final result = await useCase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (failure) => fail('Expected success but got $failure'),
        (users) => expect(users.single.id, 1),
      );
    });

    test('should propagate failure from repository', () async {
      // Arrange
      const failure = UnknownFailure('unexpected');
      final repository = FakeUserRepository(result: const Left(failure));
      final useCase = GetUsersUseCase(repository);

      // Act
      final result = await useCase();

      // Assert
      expect(repository.called, isTrue);
      result.fold(
        (err) => expect(err, failure),
        (_) => fail('Expected failure'),
      );
    });
  });
}
