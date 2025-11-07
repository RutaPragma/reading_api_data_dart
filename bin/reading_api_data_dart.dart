import 'dart:io';
import 'package:reading_api_data_dart/core/config/fake_store_api_app_config.dart';
import 'package:reading_api_data_dart/core/logger/app_logger.dart';
import 'package:reading_api_data_dart/presentation/presentation.dart';
import 'package:reading_api_data_dart/presentation/state/provider/product/product_providers_module.dart';

void main() async {
  FakeStoreApiAppConfig().initialize(baseUrl: '', connectTimeout: 10);

  final productContainer = productModuleContainer;
  final productsNotifier = productContainer.read(
    productsNotifierProvider.notifier,
  );

  final cartContainer = cartModuleContainer;
  final cartsNotifier = cartContainer.read(cartsNotifierProvider.notifier);

  final userContainer = UserModuleContainer;
  final userModuleContainer = userContainer.read(
    usersNotifierProvider.notifier,
  );

  AppLogger.info('App Dart en consola iniciada!');

  while (true) {
    AppLogger.debug('''
    Menu fakestoreapi:

    1 - Cargar todos los productos
    2 - Buscar producto por ID
    3 - Crear un producto
    4 - Cargar todos los carritos de compra
    5 - Cargar todos los usuarios
    0 - Salir
    
    ''');

    final input = inputText('Ingrese opcion de menú', defaultValue: '1');

    switch (input) {
      case '1':
        await productsNotifier.loadAllProducts();
        break;
      case '2':
        final id = inputText('Ingrese ID del producto', defaultValue: '1');
        await productsNotifier.loadProductById(int.parse(id));
        break;
      case '3':
        final title = inputText(
          'Ingrese título de producto',
          defaultValue: 'Mause Gamer',
        );
        await productsNotifier.createProduct(title);
        break;
      case '4':
        await cartsNotifier.loadAllCarts();
        break;
      case '5':
        await userModuleContainer.loadAllUsers();
        break;

      case '0':
        AppLogger.info(' Saliendo...');
        exit(0);

      default:
        AppLogger.info(' Opción inválida');
    }
  }
}

String inputText(String message, {String defaultValue = ''}) {
  stdout.write(
    '$message [${defaultValue.isNotEmpty ? defaultValue : '...'}]: ',
  );
  final value = stdin.readLineSync();
  return value != null && value.isNotEmpty ? value : defaultValue;
}
