import 'package:reading_api_data_dart/core/network/dio_client.dart';
import 'package:reading_api_data_dart/presentation/presentation.dart';
import 'package:riverpod/riverpod.dart';

import 'package:reading_api_data_dart/data/datasources/cart_remote_datasource.dart';
import 'package:reading_api_data_dart/data/repositories/carts_repository_impl.dart';
import 'package:reading_api_data_dart/domain/usecases/cart/get_carts_usecase.dart';

/// Lazily creates a container so configuration can be initialized before use.
late final ProviderContainer cartModuleContainer = ProviderContainer(
  overrides: [
    cartRemoteDataSourceProvider.overrideWithValue(
      CartRemoteDataSourceImpl(DioClient()),
    ),

    cartRepositoryProvider.overrideWithValue(
      CartRepositoryImpl(
        ProviderContainer().read(cartRemoteDataSourceProvider),
      ),
    ),

    getCartUseCaseProvider.overrideWithValue(
      GetCartsUseCase(ProviderContainer().read(cartRepositoryProvider)),
    ),
  ],
);
