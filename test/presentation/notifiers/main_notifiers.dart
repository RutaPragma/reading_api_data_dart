import 'carts_notifier_test.dart' as carts_notifier_test;
import 'global_notifier_test.dart' as global_notifier_test;
import 'products_notifier_test.dart' as products_notifier_test;
import 'users_notifier_test.dart' as users_notifier_test;

void main() {
  products_notifier_test.main();
  carts_notifier_test.main();
  users_notifier_test.main();
  global_notifier_test.main();
}
