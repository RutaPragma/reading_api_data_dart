import 'app_config_test.dart' as app_config_test;
import 'app_logger_test.dart' as app_logger_test;
import 'dio_client_test.dart' as dio_client_test;
import 'http_headers_test.dart' as http_headers_test;

void main() {
  http_headers_test.main();
  app_config_test.main();
  dio_client_test.main();
  app_logger_test.main();
}
