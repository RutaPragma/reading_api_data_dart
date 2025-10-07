import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/data/datasources/cart_remote_datasource.dart';

final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>((ref) {
  final httpClient = DioClient();
  return CartRemoteDataSourceImpl(httpClient);
});
