import 'create_product_usecase_test.dart' as create_product_usecase_test;
import 'get_carts_usecase_test.dart' as get_carts_usecase_test;
import 'get_product_by_id_usecase_test.dart'
    as get_product_by_id_usecase_test;
import 'get_products_usecase_test.dart' as get_products_usecase_test;
import 'get_users_usecase_test.dart' as get_users_usecase_test;

void main() {
  get_products_usecase_test.main();
  get_product_by_id_usecase_test.main();
  create_product_usecase_test.main();
  get_carts_usecase_test.main();
  get_users_usecase_test.main();
}
