import 'dart:io';

/// Platform detector implementation for IO platforms (mobile, desktop).
class PlatformDetector {
  /// Detects the current platform and returns a platform identifier string.
  static String detectPlatform() {
    try {
      if (Platform.isAndroid) {
        return 'android';
      } else if (Platform.isIOS) {
        return 'ios';
      } else if (Platform.isWindows) {
        return 'windows';
      } else if (Platform.isMacOS) {
        return 'macos';
      } else if (Platform.isLinux) {
        return 'linux';
      } else {
        return 'unknown';
      }
    } on Exception {
      // Fallback for web or other platforms
      return 'web';
    }
  }

  /// Checks if the current platform supports WASM.
  static bool supportsWasm() {
    try {
      // IO platforms don't support WASM
      return false;
    } on Exception {
      return false;
    }
  }
}
