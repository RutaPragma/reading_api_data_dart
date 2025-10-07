import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/network/http_client.dart';
import 'package:reading_api_data_dart/data/data.dart';
import 'package:reading_api_data_dart/domain/domain.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remote;

  CartRepositoryImpl(this.remote);

  @override
  HttpResult<List<Cart>> getCarts() async {
    final result = await remote.getCarts();
    return result.fold((failure) => Left(failure), (models) {
      return Right(models.map(CartMapper.toEntity).toList());
    });
  }
}
