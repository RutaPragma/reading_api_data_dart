class FakeStoreApiAppConfig {
  static final FakeStoreApiAppConfig _instance =
      FakeStoreApiAppConfig._internal();

  factory FakeStoreApiAppConfig() => _instance;
  FakeStoreApiAppConfig._internal();

  bool _initialized = false;
  late final String baseUrl;
  late final int connectTimeout;

  void initialize({required String baseUrl, required int connectTimeout}) {
    if (_initialized) return;
    this.baseUrl = baseUrl;
    this.connectTimeout = connectTimeout;
    _initialized = true;
  }
}
