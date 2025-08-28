/// Platform detector implementation for web platforms.
class PlatformDetector {
  /// Detects the current platform and returns a platform identifier string.
  static String detectPlatform() => 'web';

  /// Checks if the current platform supports WASM.
  static bool supportsWasm() => true;
}
