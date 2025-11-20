import 'package:logger/logger.dart';
import 'package:reading_api_data_dart/core/logger/app_logger.dart';
import 'package:test/test.dart';

void main() {
  group('AppLogger', () {
    test('should log all levels without throwing', () {
      // Arrange
      final stack = StackTrace.current;

      // Act & Assert
      expect(() => AppLogger.info('info'), returnsNormally);
      expect(() => AppLogger.warn('warn'), returnsNormally);
      expect(() => AppLogger.debug('debug'), returnsNormally);
      expect(() => AppLogger.success('success', 'title', stack), returnsNormally);
      expect(() => AppLogger.error('error', Exception('boom'), stack), returnsNormally);
    });

    test('CustomPrettyPrinter should append footer when stackTrace exists', () {
      // Arrange
      final printer = CustomPrettyPrinter();
      final event = LogEvent(
        Level.error,
        'message',
        error: 'error',
        stackTrace: StackTrace.current,
      );

      // Act
      final output = printer.log(event);

      // Assert
      expect(output.last, '--- FIN DEL BLOQUE ---');
    });
  });
}
