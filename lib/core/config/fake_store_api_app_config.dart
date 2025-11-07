class FakeStoreApiAppConfig {
  static final FakeStoreApiAppConfig _instance =
      FakeStoreApiAppConfig._internal();

  factory FakeStoreApiAppConfig() => _instance;
  FakeStoreApiAppConfig._internal();

  late final String baseUrl;
  late final int connectTimeout;

  void initialize({required String baseUrl, required int connectTimeout}) {
    this.baseUrl = baseUrl;
    this.connectTimeout = connectTimeout;
  }
}
