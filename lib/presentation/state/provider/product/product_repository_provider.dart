import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/data/repositories/products_repository_impl.dart';
import 'package:reading_api_data_dart/domain/repositories/products_repository.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product_remote_data_source_provider.dart';

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  final dataSource = ref.watch(productsRemoteDataSourceProvider);
  return ProductsRepositoryImpl(dataSource);
});
