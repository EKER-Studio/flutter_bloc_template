import 'dart:io';

import 'package:flutter_bloc_boilerplate/core/utils/cancellation_token.dart';
import 'package:flutter_bloc_boilerplate/core/utils/crash_reporter.dart';
import 'package:flutter_bloc_boilerplate/core/utils/platform_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CancellationToken', () {
    test('starts uncancelled and transitions idempotently on cancel', () async {
      final token = CancellationToken();
      expect(token.isCancelled, isFalse);

      var completed = false;
      final future = token.whenCancelled.then((_) => completed = true);

      token.throwIfCancelled();
      token.cancel();
      token.cancel();

      await future;
      expect(token.isCancelled, isTrue);
      expect(completed, isTrue);
      expect(
        token.throwIfCancelled,
        throwsA(isA<OperationCancelledException>()),
      );
      expect(
        const OperationCancelledException().toString(),
        'OperationCancelledException: operation was cancelled',
      );
    });
  });

  group('AppCrashReporter', () {
    test(
      'recordError and writeCrashLog handle errors without throwing',
      () async {
        await AppCrashReporter.recordError(
          StateError('boom at /Users/alice/app/data.db'),
          StackTrace.current,
          reason: 'context in ~/docs/file.txt',
          fatal: true,
        );
        await AppCrashReporter.writeCrashLog(
          StateError('non-fatal'),
          StackTrace.current,
        );
      },
    );
  });

  group('redactPaths', () {
    test('redacts Unix, home, file://, and Windows paths', () {
      const input =
          'Failed reading /Users/alice/app/data.db and ~/docs/file.csv and '
          'file:///var/mobile/test.txt and C:\\Users\\Bob\\db.isar';
      final result = redactPaths(input);

      expect(result, isNot(contains('/Users/alice')));
      expect(result, isNot(contains('~/docs')));
      expect(result, isNot(contains('file:///var')));
      expect(result, isNot(contains('C:\\Users')));
      expect(
        result,
        'Failed reading [REDACTED_PATH] and [REDACTED_PATH] and '
        '[REDACTED_PATH] and [REDACTED_PATH]',
      );
    });
  });

  group('NativePlatformDetector', () {
    test('matches dart:io Platform flags', () {
      const detector = NativePlatformDetector();
      expect(detector.isAndroid, Platform.isAndroid);
      expect(detector.isIOS, Platform.isIOS);
    });
  });
}
