import 'package:dartz/dartz.dart';
import 'package:reading_api_data_dart/core/error/failure.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart'
    show Product;

abstract class ProductsRepository {
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProductById(int productId);
  Future<Either<Failure, Product>> createProduct(Map<String, dynamic> product);
}
