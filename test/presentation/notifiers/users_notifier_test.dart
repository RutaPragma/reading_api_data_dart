import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/address.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/geolocation.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/name.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/user.dart';
import 'package:reading_api_data_dart/domain/repositories/user_repository.dart';
import 'package:reading_api_data_dart/domain/usecases/user/get_users_usecase.dart';
import 'package:reading_api_data_dart/presentation/state/notifier/users_notifier.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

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
  group('UsersNotifier', () {
    test('loadAllUsers should emit data when usecase succeeds', () async {
      // Arrange
      final repository = FakeUserRepository(Right([_user()]));
      final notifier = UsersNotifier(getUsers: GetUsersUseCase(repository));

      // Act
      final result = await notifier.loadAllUsers();

      // Assert
      expect(repository.called, isTrue);
      expect(result, isNotNull);
      expect(notifier.state, isA<AsyncData<List<User>>>());
      expect(notifier.state.value?.single.id, 1);
    });

    test('loadAllUsers should emit error when usecase fails', () async {
      // Arrange
      const failure = UnknownFailure('unexpected');
      final repository = FakeUserRepository(const Left(failure));
      final notifier = UsersNotifier(getUsers: GetUsersUseCase(repository));

      // Act
      final result = await notifier.loadAllUsers();

      // Assert
      expect(repository.called, isTrue);
      expect(result, isNull);
      expect(notifier.state, isA<AsyncError<List<User>>>());
      expect((notifier.state as AsyncError<List<User>>).error, failure);
    });
  });
}
