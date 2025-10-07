import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/cart_entities/cart.dart';

abstract class CartRepository {
  Future<Either<Failure, List<Cart>>> getCarts();
}
