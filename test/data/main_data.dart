import 'datasources/main_datasources.dart' as main_data_sources;
import 'mappers/main_mappers.dart' as main_mappers;
import 'repositories/main_repositories.dart' as main_repositories;

void main() {
  main_mappers.main();
  main_data_sources.main();
  main_repositories.main();
}
