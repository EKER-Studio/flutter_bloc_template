import 'dart:io';

/// Abstraction for querying the host operating system.
///
/// Isolates `dart:io` [Platform] checks so callers stay unit-testable.
abstract interface class PlatformDetector {
  /// Whether the app is running on Android.
  bool get isAndroid;

  /// Whether the app is running on iOS.
  bool get isIOS;
}

/// Production [PlatformDetector] backed by `dart:io`'s [Platform].
class NativePlatformDetector implements PlatformDetector {
  /// Creates a [NativePlatformDetector].
  const NativePlatformDetector();

  @override
  bool get isAndroid => Platform.isAndroid;

  @override
  bool get isIOS => Platform.isIOS;
}
