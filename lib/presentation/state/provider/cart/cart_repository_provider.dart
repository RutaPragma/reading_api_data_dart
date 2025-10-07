import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/data/repositories/carts_repository_impl.dart';
import 'package:reading_api_data_dart/domain/repositories/cart_repository.dart';
import 'package:reading_api_data_dart/presentation/state/provider/cart/cart_remote_data_source_provider.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final dataSource = ref.watch(cartRemoteDataSourceProvider);
  return CartRepositoryImpl(dataSource);
});
