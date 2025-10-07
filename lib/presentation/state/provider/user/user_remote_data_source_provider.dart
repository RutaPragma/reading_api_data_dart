import 'package:riverpod/riverpod.dart';
import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/data/datasources/user_remote_datasource.dart';

final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  final httpClient = DioClient();
  return UserRemoteDataSourceImpl(httpClient);
});
