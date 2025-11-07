import 'package:reading_api_data_dart/core/logger/app_logger.dart';
import 'package:reading_api_data_dart/domain/entities/product_entities/product.dart';
import 'package:reading_api_data_dart/domain/usecases/product/product.dart';
import 'package:reading_api_data_dart/presentation/state/notifier/notifier.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product.dart';
import 'package:riverpod/riverpod.dart';

class ProductsNotifier extends StateNotifier<ProductsState> {
  ProductsNotifier({
    required GetProductsUseCase getProducts,
    required GetProductByIdUseCase getProductById,
    required CreateProductUseCase createProduct,
  }) : _getProducts = getProducts,
       _getProductById = getProductById,
       _createProduct = createProduct,
       super(const ProductsLoading());

  final GetProductsUseCase _getProducts;
  final GetProductByIdUseCase _getProductById;
  final CreateProductUseCase _createProduct;

  Future<List<Product>?> loadAllProducts() async {
    state = const ProductsLoading();
    final result = await _getProducts();

    return result.fold(
      (failure) {
        state = ProductsError(failure.message);
        AppLogger.error(state.toString());
        return null;
      },
      (products) {
        state = ProductsListLoaded(products);
        AppLogger.success(
          products.toString(),
          'loadAllProducts',
          StackTrace.fromString('Lista de productos'),
        );
        return products;
      },
    );
  }

  Future<Product?> loadProductById(int id) async {
    state = const ProductsLoading();
    final result = await _getProductById(id);
    return result.fold(
      (failure) {
        AppLogger.error(
          failure.message.toString(),
          'loadProductById',
          StackTrace.fromString('Consulta de producto por id => product:$id'),
        );
        state = ProductsError(failure.message);
        return null;
      },
      (product) {
        AppLogger.success(
          product.toString(),
          'loadProductById',
          StackTrace.fromString('Consulta de producto por id => product:$id'),
        );
        state = ProductDetailLoaded(product);
        return product;
      },
    );
  }

  Future<void> createProduct(String productTitle, {int productId = 0}) async {
    state = const ProductsLoading();
    final Map<String, dynamic> product = {
      'id': productId,
      'title': productTitle,
      'price': 0.1,
      'description': 'Nuevo producto',
      'category': 'jewelery',
      'image':
          'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_QL65_ML3_t.png',
      'rating': {'rice': 3.9, 'count': 120},
    };

    final result = await _createProduct(product);
    result.fold(
      (failure) {
        state = ProductsError(failure.message);
        AppLogger.error(failure.message.toString());
      },

      (product) {
        AppLogger.success(
          product.toString(),
          'createProduct',
          StackTrace.fromString('Crear un producto'),
        );
        state = ProductDetailLoaded(product);
      },
    );
  }
}

final productsNotifierProvider =
    StateNotifierProvider.autoDispose<ProductsNotifier, ProductsState>((ref) {
      final getProducts = ref.watch(getProductsUseCaseProvider);
      final getProductById = ref.watch(getProductByIdUseCaseProvider);
      final createProduct = ref.watch(createProductUseCaseProvider);

      return ProductsNotifier(
        getProducts: getProducts,
        getProductById: getProductById,
        createProduct: createProduct,
      );
    });
