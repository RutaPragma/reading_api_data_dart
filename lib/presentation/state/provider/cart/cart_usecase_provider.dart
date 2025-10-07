import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/domain/usecases/usecases.dart';
import 'package:reading_api_data_dart/presentation/state/provider/cart/cart_repository_provider.dart';

final getCartUseCaseProvider = Provider<GetCartsUseCase>((ref) {
  final repository = ref.watch(cartRepositoryProvider);
  return GetCartsUseCase(repository);
});
