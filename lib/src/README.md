# Source Code Documentation

This directory contains the core implementation of the `flutter_smart_suggestions` package.

## Directory Structure

```
lib/src/
├── models/           # Data models
├── utils/            # Utility functions
├── widgets/          # Flutter widgets
├── smart_suggestions.dart      # Main entry point
├── suggestion_engine.dart      # Core suggestion logic
└── suggestion_provider.dart    # Provider interface
```

## Core Components

### 1. SmartSuggestions (Main Entry Point)

The `SmartSuggestions` class is the main entry point for the package. It provides:

- **Factory constructors** for common use cases (email, search, address, name)
- **Platform detection** and WASM compatibility checking
- **Provider management** (add/remove providers)
- **High-level API** for getting suggestions

**Key Methods:**
- `getSuggestions()` - Get suggestions for any input
- `getSuggestionsForFieldType()` - Get field-specific suggestions
- `addProvider()` / `removeProvider()` - Manage suggestion providers

**Usage Example:**
```dart
final smartSuggestions = SmartSuggestions.forUseCase('email');
final suggestions = await smartSuggestions.getSuggestions(
  inputText: 'user@',
  cursorPosition: 5,
  fieldType: 'email',
);
```

### 2. SuggestionEngine

The `SuggestionEngine` coordinates multiple suggestion providers and manages the suggestion generation process.

**Features:**
- **Provider coordination** - Manages multiple suggestion sources
- **Priority-based ordering** - Higher priority providers are consulted first
- **Duplicate removal** - Eliminates duplicate suggestions
- **Smart ranking** - Sorts suggestions by relevance and match quality
- **Error handling** - Continues processing even if some providers fail

**Key Methods:**
- `generateSuggestions()` - Main suggestion generation method
- `addProvider()` / `removeProvider()` - Provider management
- `_removeDuplicates()` - Internal duplicate removal
- `_sortSuggestions()` - Internal suggestion sorting

### 3. SuggestionProvider

Abstract interface that defines how to provide suggestions. Implement this class to create custom suggestion sources.

**Required Methods:**
- `getSuggestions(SuggestionContext context)` - Generate suggestions
- `canHandle(SuggestionContext context)` - Check if provider can handle context

**Optional Overrides:**
- `priority` - Provider priority (higher = consulted first)
- `maxSuggestions` - Maximum suggestions to return
- `supportsPlatform(String platform)` - Platform compatibility
- `supportsWasm` - WASM compatibility

**Built-in Implementations:**
- `StaticSuggestionProvider` - Returns static suggestion lists
- `FilteredSuggestionProvider` - Filters suggestions based on input

### 4. Data Models

#### Suggestion
Represents a single suggestion item with:
- `text` - The suggestion text
- `description` - Optional description/subtitle
- `icon` - Optional icon data
- `metadata` - Optional additional data
- `relevanceScore` - Relevance score (0.0 to 1.0)
- `isSelected` - Whether suggestion is currently selected

#### SuggestionContext
Provides context for generating suggestions:
- `inputText` - Current input text
- `cursorPosition` - Current cursor position
- `fieldType` - Type of input field
- `platform` - Current platform
- `isWasm` - Whether running in WASM mode

### 5. Utility Functions

The `SuggestionUtils` class provides helper functions:

- **Platform Detection** - Identify current platform
- **WASM Support** - Check WASM compatibility
- **Text Processing** - Normalize and process text
- **String Matching** - Calculate similarity and distance
- **Performance** - Debouncing and throttling utilities

## Implementation Details

### Suggestion Ranking Algorithm

The engine uses a multi-factor ranking system:

1. **Relevance Score** - Provider-assigned relevance (0.0 to 1.0)
2. **Match Quality** - How well suggestion matches input
3. **Text Length** - Shorter suggestions preferred for exact matches

### Match Quality Calculation

```dart
double _calculateMatchScore(Suggestion suggestion, SuggestionContext context) {
  // Exact match: 1.0
  // Starts with input: 0.8
  // Contains input: 0.6
  // Word-based matching: 0.2-0.4
}
```

### Platform-Specific Optimizations

- **Mobile** - Touch-friendly UI, gesture support
- **Desktop** - Keyboard navigation, mouse interactions
- **Web** - WASM compatibility, browser optimizations

### Performance Optimizations

- **Debouncing** - Configurable input debouncing
- **Lazy Loading** - Suggestions generated on-demand
- **Caching** - Intelligent suggestion caching
- **Memory Management** - Efficient data structures

## Extension Points

### Custom Suggestion Providers

```dart
class MyCustomProvider extends SuggestionProvider {
  @override
  Future<List<Suggestion>> getSuggestions(SuggestionContext context) async {
    // Your custom logic here
    return [
      const Suggestion(
        text: 'Custom Suggestion',
        description: 'From custom provider',
        relevanceScore: 0.9,
      ),
    ];
  }

  @override
  bool canHandle(SuggestionContext context) {
    return context.fieldType == 'my_custom_type';
  }

  @override
  int get priority => 100; // High priority
}
```

### Custom Suggestion Types

Extend the `Suggestion` class for domain-specific needs:

```dart
class EmailSuggestion extends Suggestion {
  final String domain;
  final bool isVerified;
  
  const EmailSuggestion({
    required super.text,
    required this.domain,
    this.isVerified = false,
    super.relevanceScore,
  });
}
```

## Testing Strategy

### Unit Tests
- Model validation and behavior
- Provider interface compliance
- Engine coordination logic
- Utility function correctness

### Integration Tests
- Provider interaction
- End-to-end suggestion flow
- Platform-specific behavior
- Performance characteristics

### Widget Tests
- UI component behavior
- User interaction handling
- Accessibility compliance
- Cross-platform compatibility

## Future Enhancements

### Planned Features
- **Machine Learning** - AI-powered suggestion ranking
- **User Behavior** - Learning from user selections
- **Offline Support** - Local suggestion caching
- **Internationalization** - Multi-language support

### Performance Improvements
- **Parallel Processing** - Concurrent provider execution
- **Smart Caching** - Predictive suggestion caching
- **Memory Optimization** - Reduced memory footprint
- **Bundle Optimization** - Smaller package size

## Contributing

When contributing to the source code:

1. **Follow the Architecture** - Maintain the established patterns
2. **Add Tests** - Ensure new code is well-tested
3. **Document Changes** - Update this documentation
4. **Performance** - Consider performance implications
5. **Platform Support** - Ensure cross-platform compatibility

## Code Quality

The source code follows strict quality standards:

- **Linting** - Comprehensive linting rules
- **Documentation** - Complete API documentation
- **Type Safety** - Strong typing throughout
- **Error Handling** - Graceful error handling
- **Performance** - Optimized for speed and memory
