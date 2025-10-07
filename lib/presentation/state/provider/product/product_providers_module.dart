import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/data/datasources/products_remote_datasource.dart';
import 'package:reading_api_data_dart/data/repositories/products_repository_impl.dart';
import 'package:reading_api_data_dart/domain/usecases/product/product.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product.dart';
import 'package:riverpod/riverpod.dart';

final productModuleContainer = ProviderContainer(
  overrides: [
    productsRemoteDataSourceProvider.overrideWithValue(
      ProductsRemoteDataSourceImpl(DioClient()),
    ),

    productsRepositoryProvider.overrideWithValue(
      ProductsRepositoryImpl(
        ProviderContainer().read(productsRemoteDataSourceProvider),
      ),
    ),

    getProductsUseCaseProvider.overrideWithValue(
      GetProductsUseCase(ProviderContainer().read(productsRepositoryProvider)),
    ),

    createProductUseCaseProvider.overrideWithValue(
      CreateProductUseCase(
        ProviderContainer().read(productsRepositoryProvider),
      ),
    ),

    getProductByIdUseCaseProvider.overrideWithValue(
      GetProductByIdUseCase(
        ProviderContainer().read(productsRepositoryProvider),
      ),
    ),
  ],
);
