import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';

sealed class ProductsState {
  const ProductsState();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsListLoaded extends ProductsState {
  final List<Product> products;
  const ProductsListLoaded(this.products);
}

class ProductDetailLoaded extends ProductsState {
  final Product product;
  const ProductDetailLoaded(this.product);
}

class ProductsError extends ProductsState {
  final String message;
  const ProductsError(this.message);
}
