import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/domain.dart';

class GetUsersUseCase {
  final UserRepository repository;

  GetUsersUseCase(this.repository);

  Future<Either<Failure, List<User>>> call() async {
    return await repository.getUsers();
  }
}
