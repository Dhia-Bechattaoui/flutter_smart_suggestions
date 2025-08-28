import 'package:flutter_smart_suggestions/src/models/suggestion.dart';
import 'package:flutter_smart_suggestions/src/models/suggestion_context.dart';
import 'package:flutter_smart_suggestions/src/suggestion_engine.dart';
import 'package:flutter_smart_suggestions/src/suggestion_provider.dart';
import 'package:flutter_smart_suggestions/src/utils/suggestion_utils.dart';

/// Main class that provides context-aware input suggestions and autocomplete
/// functionality.
///
/// This class coordinates the suggestion engine and providers to deliver
/// intelligent suggestions based on user input and context.
class SmartSuggestions {
  /// Creates a new SmartSuggestions instance.
  ///
  /// [providers] - Optional list of suggestion providers to use
  /// [maxSuggestions] - Maximum number of suggestions to return
  /// [debounceTime] - Time to wait before generating suggestions
  SmartSuggestions({
    List<SuggestionProvider>? providers,
    int maxSuggestions = 10,
    Duration? debounceTime,
  })  : _engine = SuggestionEngine(
          providers: providers,
          maxSuggestions: maxSuggestions,
          debounceTime: debounceTime,
        ),
        _platform = SuggestionUtils.detectPlatform(),
        _isWasm = SuggestionUtils.supportsWasm();

  /// Creates a pre-configured SmartSuggestions instance for common use cases.
  ///
  /// [useCase] - The type of suggestions you need
  /// [customProviders] - Additional custom providers to include
  factory SmartSuggestions.forUseCase(
    String useCase, {
    List<SuggestionProvider>? customProviders,
  }) {
    final providers = <SuggestionProvider>[];

    // Add use case specific providers
    switch (useCase.toLowerCase()) {
      case 'email':
        providers.addAll(_createEmailProviders());
        break;
      case 'search':
        providers.addAll(_createSearchProviders());
        break;
      case 'address':
        providers.addAll(_createAddressProviders());
        break;
      case 'name':
        providers.addAll(_createNameProviders());
        break;
      default:
        // Generic providers for unknown use cases
        providers.addAll(_createGenericProviders());
    }

    // Add custom providers
    if (customProviders != null) {
      providers.addAll(customProviders);
    }

    return SmartSuggestions(providers: providers);
  }

  final SuggestionEngine _engine;
  final String _platform;
  final bool _isWasm;

  /// Adds a new suggestion provider to the engine.
  void addProvider(SuggestionProvider provider) =>
      _engine.addProvider(provider);

  /// Removes a suggestion provider from the engine.
  void removeProvider(SuggestionProvider provider) =>
      _engine.removeProvider(provider);

  /// Generates suggestions based on the given input text and cursor position.
  ///
  /// [inputText] - The current text in the input field
  /// [cursorPosition] - The current cursor position
  /// [fieldType] - Optional type of input field (email, search, etc.)
  /// [additionalContext] - Optional additional context data
  Future<List<Suggestion>> getSuggestions({
    required String inputText,
    required int cursorPosition,
    String? fieldType,
    Map<String, dynamic>? additionalContext,
  }) async {
    final context = SuggestionContext(
      inputText: inputText,
      cursorPosition: cursorPosition,
      fieldType: fieldType,
      additionalContext: additionalContext,
      platform: _platform,
      isWasm: _isWasm,
    );

    return _engine.generateSuggestions(context);
  }

  /// Generates suggestions for a specific field type.
  ///
  /// This method is useful when you want to get suggestions
  /// that are specifically tailored for certain types of input.
  Future<List<Suggestion>> getSuggestionsForFieldType({
    required String fieldType,
    required String inputText,
    required int cursorPosition,
    Map<String, dynamic>? additionalContext,
  }) async {
    final context = SuggestionContext(
      inputText: inputText,
      cursorPosition: cursorPosition,
      fieldType: fieldType,
      additionalContext: additionalContext,
      platform: _platform,
      isWasm: _isWasm,
    );

    return _engine.generateSuggestions(context);
  }

  /// Gets the current platform identifier.
  String get platform => _platform;

  /// Checks if the current platform supports WASM.
  bool get isWasm => _isWasm;

  /// Gets the current number of suggestion providers.
  int get providerCount => _engine.providerCount;

  /// Gets the maximum number of suggestions that can be generated.
  int get maxSuggestions => _engine.maxSuggestions;

  /// Gets the debounce time used for input handling.
  Duration get debounceTime => _engine.debounceTime;

  /// Creates email-specific suggestion providers.
  static List<SuggestionProvider> _createEmailProviders() => [
        StaticSuggestionProvider(
          [
            const Suggestion(
              text: 'gmail.com',
              description: 'Google Mail',
              relevanceScore: 0.9,
            ),
            const Suggestion(
              text: 'yahoo.com',
              description: 'Yahoo Mail',
              relevanceScore: 0.8,
            ),
            const Suggestion(
              text: 'outlook.com',
              description: 'Microsoft Outlook',
              relevanceScore: 0.8,
            ),
            const Suggestion(
              text: 'hotmail.com',
              description: 'Hotmail',
              relevanceScore: 0.7,
            ),
          ],
          fieldType: 'email',
        ),
      ];

  /// Creates search-specific suggestion providers.
  static List<SuggestionProvider> _createSearchProviders() => [
        StaticSuggestionProvider(
          [
            const Suggestion(
              text: 'how to',
              description: 'Tutorial search',
              relevanceScore: 0.9,
            ),
            const Suggestion(
              text: 'best',
              description: 'Recommendation search',
              relevanceScore: 0.8,
            ),
            const Suggestion(
              text: 'compare',
              description: 'Comparison search',
              relevanceScore: 0.8,
            ),
          ],
          fieldType: 'search',
        ),
      ];

  /// Creates address-specific suggestion providers.
  static List<SuggestionProvider> _createAddressProviders() => [
        StaticSuggestionProvider(
          [
            const Suggestion(
              text: '123 Main St',
              description: 'Common street pattern',
              relevanceScore: 0.7,
            ),
            const Suggestion(
              text: 'Apt',
              description: 'Apartment abbreviation',
              relevanceScore: 0.6,
            ),
            const Suggestion(
              text: 'Suite',
              description: 'Suite abbreviation',
              relevanceScore: 0.6,
            ),
          ],
          fieldType: 'address',
        ),
      ];

  /// Creates name-specific suggestion providers.
  static List<SuggestionProvider> _createNameProviders() => [
        StaticSuggestionProvider(
          [
            const Suggestion(
              text: 'John',
              description: 'Common first name',
              relevanceScore: 0.7,
            ),
            const Suggestion(
              text: 'Smith',
              description: 'Common last name',
              relevanceScore: 0.7,
            ),
            const Suggestion(
              text: 'Jr.',
              description: 'Junior suffix',
              relevanceScore: 0.5,
            ),
            const Suggestion(
              text: 'Sr.',
              description: 'Senior suffix',
              relevanceScore: 0.5,
            ),
          ],
          fieldType: 'name',
        ),
      ];

  /// Creates generic suggestion providers.
  static List<SuggestionProvider> _createGenericProviders() => [
        StaticSuggestionProvider([
          const Suggestion(
            text: 'example',
            description: 'Generic example',
            relevanceScore: 0.5,
          ),
        ]),
      ];
}
