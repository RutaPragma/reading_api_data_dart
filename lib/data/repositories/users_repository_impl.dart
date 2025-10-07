import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/data.dart';
import 'package:reading_api_data_dart/domain/domain.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remote;

  UserRepositoryImpl(this.remote);

  @override
  HttpResult<List<User>> getUsers() async {
    final result = await remote.getUser();
    return result.fold((failure) => Left(failure), (models) {
      return Right(models.map(UserMapper.toEntity).toList());
    });
  }
}
