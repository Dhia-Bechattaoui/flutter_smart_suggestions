import 'dart:async';

import 'package:flutter_smart_suggestions/src/utils/suggestion_utils_io.dart'
    if (dart.library.js_interop) 'package:flutter_smart_suggestions/src/utils/suggestion_utils_web.dart';

/// Utility functions for working with suggestions and platform detection.
class SuggestionUtils {
  SuggestionUtils._();

  /// Detects the current platform and returns a platform identifier string.
  static String detectPlatform() => PlatformDetector.detectPlatform();

  /// Checks if the current platform supports WASM.
  static bool supportsWasm() => PlatformDetector.supportsWasm();

  /// Normalizes text for better matching by removing extra whitespace
  /// and converting to lowercase.
  static String normalizeText(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Calculates the Levenshtein distance between two strings.
  /// This is useful for fuzzy matching suggestions.
  static int levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    final matrix = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (var i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }
    for (var j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (var i = 1; i <= s1.length; i++) {
      for (var j = 1; j <= s2.length; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[s1.length][s2.length];
  }

  /// Calculates a similarity score between two strings (0.0 to 1.0).
  /// Higher values indicate more similar strings.
  static double calculateSimilarity(String s1, String s2) {
    if (s1.isEmpty && s2.isEmpty) return 1;
    if (s1.isEmpty || s2.isEmpty) return 0;

    final distance = levenshteinDistance(s1, s2);
    final maxLength = s1.length > s2.length ? s1.length : s2.length;

    return 1.0 - (distance / maxLength);
  }

  /// Splits text into words for better suggestion matching.
  static List<String> splitIntoWords(String text) => text
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word.toLowerCase())
      .toList();

  /// Checks if a suggestion text matches the input text using various strategies.
  static bool matchesInput(String suggestion, String input) {
    if (input.isEmpty) return true;

    final normalizedSuggestion = normalizeText(suggestion);
    final normalizedInput = normalizeText(input);

    // Exact match
    if (normalizedSuggestion == normalizedInput) return true;

    // Starts with input
    if (normalizedSuggestion.startsWith(normalizedInput)) return true;

    // Contains input
    if (normalizedSuggestion.contains(normalizedInput)) return true;

    // Word-based matching
    final inputWords = splitIntoWords(input);
    final suggestionWords = splitIntoWords(suggestion);

    for (final inputWord in inputWords) {
      var hasMatch = false;
      for (final suggestionWord in suggestionWords) {
        if (suggestionWord.startsWith(inputWord) ||
            suggestionWord.contains(inputWord)) {
          hasMatch = true;
          break;
        }
      }
      if (!hasMatch) return false;
    }

    return true;
  }

  /// Debounces a function call to avoid excessive execution.
  static Timer debounce(
    void Function() callback,
    Duration duration,
  ) =>
      Timer(duration, callback);

  /// Throttles a function call to limit execution frequency.
  static Timer throttle(
    void Function() callback,
    Duration duration,
  ) =>
      Timer(duration, callback);
}
