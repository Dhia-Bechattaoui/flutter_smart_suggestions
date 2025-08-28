import 'package:flutter_smart_suggestions/src/models/suggestion.dart';
import 'package:flutter_smart_suggestions/src/models/suggestion_context.dart';

/// Abstract class that defines the interface for providing suggestions.
/// Implement this class to create custom suggestion providers.
abstract class SuggestionProvider {
  /// Returns a list of suggestions based on the given context.
  ///
  /// This method should be implemented by subclasses to provide
  /// domain-specific suggestions.
  Future<List<Suggestion>> getSuggestions(SuggestionContext context);

  /// Returns whether this provider can handle the given context.
  ///
  /// Override this method to filter when this provider should be used.
  bool canHandle(SuggestionContext context) => true;

  /// Returns the priority of this provider (higher numbers = higher priority).
  ///
  /// Providers with higher priority will be consulted first.
  int get priority => 0;

  /// Returns the maximum number of suggestions this provider should return.
  ///
  /// Override this method to limit the number of suggestions.
  int get maxSuggestions => 10;

  /// Returns whether this provider should be used for the given platform.
  ///
  /// Override this method to provide platform-specific behavior.
  bool supportsPlatform(String platform) => true;

  /// Returns whether this provider supports WASM mode.
  ///
  /// Override this method to provide WASM-specific behavior.
  bool get supportsWasm => true;
}

/// A simple suggestion provider that returns static suggestions.
class StaticSuggestionProvider extends SuggestionProvider {
  StaticSuggestionProvider(
    this._suggestions, {
    String? fieldType,
    String? platform,
  })  : _fieldType = fieldType,
        _platform = platform;

  final List<Suggestion> _suggestions;
  final String? _fieldType;
  final String? _platform;

  @override
  Future<List<Suggestion>> getSuggestions(SuggestionContext context) async =>
      _suggestions.take(maxSuggestions).toList();

  @override
  bool canHandle(SuggestionContext context) {
    if (_fieldType != null && context.fieldType != _fieldType) {
      return false;
    }
    if (_platform != null && context.platform != _platform) {
      return false;
    }
    return true;
  }

  @override
  bool supportsPlatform(String platform) =>
      _platform == null || _platform == platform;
}

/// A suggestion provider that filters suggestions based on input text.
class FilteredSuggestionProvider extends SuggestionProvider {
  FilteredSuggestionProvider(
    this._allSuggestions, {
    String? fieldType,
  }) : _fieldType = fieldType;

  final List<Suggestion> _allSuggestions;
  final String? _fieldType;

  @override
  Future<List<Suggestion>> getSuggestions(SuggestionContext context) async {
    if (context.inputText.isEmpty) {
      return _allSuggestions.take(maxSuggestions).toList();
    }

    final filtered = _allSuggestions
        .where(
          (suggestion) => suggestion.text.toLowerCase().contains(
                context.inputText.toLowerCase(),
              ),
        )
        .toList();

    // Sort by relevance score and then by text length
    filtered.sort((a, b) {
      final scoreComparison = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreComparison != 0) return scoreComparison;
      return a.text.length.compareTo(b.text.length);
    });

    return filtered.take(maxSuggestions).toList();
  }

  @override
  bool canHandle(SuggestionContext context) =>
      _fieldType == null || context.fieldType == _fieldType;
}
