import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/domain/usecases/usecases.dart';
import 'package:reading_api_data_dart/presentation/state/provider/user/user_repository_provider.dart';

final getUserUseCaseProvider = Provider<GetUsersUseCase>((ref) {
  final repository = ref.watch(usersRepositoryProvider);
  return GetUsersUseCase(repository);
});
