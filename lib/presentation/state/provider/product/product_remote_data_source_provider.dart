import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/data/datasources/products_remote_datasource.dart';

final productsRemoteDataSourceProvider = Provider<ProductsRemoteDataSource>((
  ref,
) {
  final httpClient = DioClient();
  return ProductsRemoteDataSourceImpl(httpClient);
});
