import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/presentation/presentation.dart';
import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/data/datasources/user_remote_datasource.dart';
import 'package:reading_api_data_dart/data/repositories/users_repository_impl.dart';
import 'package:reading_api_data_dart/domain/usecases/user/get_users_usecase.dart';

final UserModuleContainer = ProviderContainer(
  overrides: [
    userRemoteDataSourceProvider.overrideWithValue(
      UserRemoteDataSourceImpl(DioClient()),
    ),

    usersRepositoryProvider.overrideWithValue(
      UserRepositoryImpl(
        ProviderContainer().read(userRemoteDataSourceProvider),
      ),
    ),

    getUserUseCaseProvider.overrideWithValue(
      GetUsersUseCase(ProviderContainer().read(usersRepositoryProvider)),
    ),
  ],
);
