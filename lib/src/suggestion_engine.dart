import 'package:flutter_smart_suggestions/src/models/suggestion.dart';
import 'package:flutter_smart_suggestions/src/models/suggestion_context.dart';
import 'package:flutter_smart_suggestions/src/suggestion_provider.dart';

/// Coordinates multiple suggestion providers and manages the suggestion generation
/// process.
class SuggestionEngine {
  /// Creates a new suggestion engine with the given providers.
  SuggestionEngine({
    List<SuggestionProvider>? providers,
    int maxSuggestions = 10,
    Duration? debounceTime,
  })  : _providers = providers ?? [],
        _maxSuggestions = maxSuggestions,
        _debounceTime = debounceTime ?? const Duration(milliseconds: 300);

  final List<SuggestionProvider> _providers;
  final int _maxSuggestions;
  final Duration _debounceTime;

  /// Adds a new suggestion provider to the engine.
  void addProvider(SuggestionProvider provider) {
    _providers.add(provider);
    // Sort providers by priority (highest first)
    _providers.sort((a, b) => b.priority.compareTo(a.priority));
  }

  /// Removes a suggestion provider from the engine.
  void removeProvider(SuggestionProvider provider) =>
      _providers.remove(provider);

  /// Generates suggestions based on the given context.
  ///
  /// This method coordinates all available providers and returns
  /// the best suggestions based on priority and relevance.
  Future<List<Suggestion>> generateSuggestions(
    SuggestionContext context,
  ) async {
    final allSuggestions = <Suggestion>[];

    // Collect suggestions from all applicable providers
    for (final provider in _providers) {
      if (!provider.canHandle(context) ||
          !provider.supportsPlatform(context.platform) ||
          (context.isWasm && !provider.supportsWasm)) {
        continue;
      }

      try {
        final suggestions = await provider.getSuggestions(context);
        allSuggestions.addAll(suggestions);
      } on Exception catch (e) {
        // Log error but continue with other providers
        print('Error getting suggestions from provider: $e');
      }
    }

    // Remove duplicates and sort by relevance
    final uniqueSuggestions = _removeDuplicates(allSuggestions);
    final sortedSuggestions = _sortSuggestions(uniqueSuggestions, context);

    // Return top suggestions up to the limit
    return sortedSuggestions.take(_maxSuggestions).toList();
  }

  /// Removes duplicate suggestions based on text content.
  List<Suggestion> _removeDuplicates(List<Suggestion> suggestions) {
    final seen = <String>{};
    return suggestions.where((suggestion) {
      if (seen.contains(suggestion.text)) {
        return false;
      }
      seen.add(suggestion.text);
      return true;
    }).toList();
  }

  /// Sorts suggestions by relevance score and other factors.
  List<Suggestion> _sortSuggestions(
    List<Suggestion> suggestions,
    SuggestionContext context,
  ) {
    suggestions.sort((a, b) {
      // First, sort by relevance score (higher is better)
      final scoreComparison = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreComparison != 0) return scoreComparison;

      // Then, sort by how well the suggestion matches the current input
      final aMatch = _calculateMatchScore(a, context);
      final bMatch = _calculateMatchScore(b, context);
      final matchComparison = bMatch.compareTo(aMatch);
      if (matchComparison != 0) return matchComparison;

      // Finally, sort by text length (shorter is better for exact matches)
      return a.text.length.compareTo(b.text.length);
    });
    return suggestions;
  }

  /// Calculates a match score for a suggestion based on the context.
  double _calculateMatchScore(
    Suggestion suggestion,
    SuggestionContext context,
  ) {
    if (context.inputText.isEmpty) return 0.0;

    final input = context.inputText.toLowerCase();
    final suggestionText = suggestion.text.toLowerCase();

    // Exact match gets highest score
    if (suggestionText == input) return 1.0;

    // Starts with input gets high score
    if (suggestionText.startsWith(input)) return 0.8;

    // Contains input gets medium score
    if (suggestionText.contains(input)) return 0.6;

    // Partial word match gets lower score
    final inputWords = input.split(RegExp(r'\s+'));
    final suggestionWords = suggestionText.split(RegExp(r'\s+'));

    double wordScore = 0.0;
    for (final inputWord in inputWords) {
      if (inputWord.isEmpty) continue;
      for (final suggestionWord in suggestionWords) {
        if (suggestionWord.startsWith(inputWord)) {
          wordScore += 0.4;
        } else if (suggestionWord.contains(inputWord)) {
          wordScore += 0.2;
        }
      }
    }

    return wordScore / inputWords.length;
  }

  /// Returns the current number of providers.
  int get providerCount => _providers.length;

  /// Returns the maximum number of suggestions that can be generated.
  int get maxSuggestions => _maxSuggestions;

  /// Returns the debounce time used for input handling.
  Duration get debounceTime => _debounceTime;
}
