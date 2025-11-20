import 'package:reading_api_data_dart/presentation/state/notifier/global_notifier.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

void main() {
  group('Global notifiers', () {
    test('should expose default values', () {
      // Arrange
      final container = ProviderContainer();

      // Act
      final counter = container.read(counterProvider);
      final loading = container.read(loadingProvider);

      // Assert
      expect(counter, 1);
      expect(loading, isFalse);
    });

    test('should allow state updates', () {
      // Arrange
      final container = ProviderContainer();

      // Act
      container.read(counterProvider.notifier).state++;
      container.read(loadingProvider.notifier).state = true;

      // Assert
      expect(container.read(counterProvider), 2);
      expect(container.read(loadingProvider), isTrue);
    });
  });
}
