import 'package:flutter/foundation.dart';

/// Provides context information for generating relevant suggestions.
@immutable
class SuggestionContext {
  const SuggestionContext({
    required this.inputText,
    required this.cursorPosition,
    this.selectionStart,
    this.selectionEnd,
    this.fieldType,
    this.additionalContext,
    this.platform = 'unknown',
    this.isWasm = false,
  });

  /// The current input text
  final String inputText;

  /// The cursor position in the input text
  final int cursorPosition;

  /// The current selection range
  final int? selectionStart;
  final int? selectionEnd;

  /// The type of input field (email, search, etc.)
  final String? fieldType;

  /// Additional context data
  final Map<String, dynamic>? additionalContext;

  /// The current platform (iOS, Android, Web, Windows, macOS, Linux)
  final String platform;

  /// Whether the app is running in WASM mode (for web)
  final bool isWasm;

  /// Creates a copy of this context with updated values
  SuggestionContext copyWith({
    String? inputText,
    int? cursorPosition,
    int? selectionStart,
    int? selectionEnd,
    String? fieldType,
    Map<String, dynamic>? additionalContext,
    String? platform,
    bool? isWasm,
  }) =>
      SuggestionContext(
        inputText: inputText ?? this.inputText,
        cursorPosition: cursorPosition ?? this.cursorPosition,
        selectionStart: selectionStart ?? this.selectionStart,
        selectionEnd: selectionEnd ?? this.selectionEnd,
        fieldType: fieldType ?? this.fieldType,
        additionalContext: additionalContext ?? this.additionalContext,
        platform: platform ?? this.platform,
        isWasm: isWasm ?? this.isWasm,
      );

  /// Gets the word at the current cursor position
  String get currentWord {
    if (inputText.isEmpty || cursorPosition == 0) return '';

    final beforeCursor = inputText.substring(0, cursorPosition);
    final words = beforeCursor.split(RegExp(r'\s+'));
    return words.last;
  }

  /// Gets the text before the cursor
  String get textBeforeCursor {
    if (cursorPosition == 0) return '';
    return inputText.substring(0, cursorPosition);
  }

  /// Gets the text after the cursor
  String get textAfterCursor {
    if (cursorPosition >= inputText.length) return '';
    return inputText.substring(cursorPosition);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SuggestionContext &&
        other.inputText == inputText &&
        other.cursorPosition == cursorPosition &&
        other.selectionStart == selectionStart &&
        other.selectionEnd == selectionEnd &&
        other.fieldType == fieldType &&
        other.platform == platform &&
        other.isWasm == isWasm;
  }

  @override
  int get hashCode =>
      inputText.hashCode ^
      cursorPosition.hashCode ^
      selectionStart.hashCode ^
      selectionEnd.hashCode ^
      fieldType.hashCode ^
      platform.hashCode ^
      isWasm.hashCode;

  @override
  String toString() => 'SuggestionContext(inputText: $inputText, '
      'cursorPosition: $cursorPosition, platform: $platform)';
}
