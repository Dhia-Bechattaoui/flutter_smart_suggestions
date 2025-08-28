import 'package:flutter/foundation.dart';

/// Represents a single suggestion item that can be displayed to the user.
@immutable
class Suggestion {
  const Suggestion({
    required this.text,
    this.description,
    this.icon,
    this.metadata,
    this.relevanceScore = 0.0,
    this.isSelected = false,
  });

  /// The text to display as the suggestion
  final String text;

  /// Optional description or subtitle for the suggestion
  final String? description;

  /// Optional icon data for the suggestion
  final String? icon;

  /// Optional metadata associated with the suggestion
  final Map<String, dynamic>? metadata;

  /// Relevance score for sorting suggestions (higher is more relevant)
  final double relevanceScore;

  /// Whether this suggestion is currently selected
  final bool isSelected;

  /// Creates a copy of this suggestion with updated values
  Suggestion copyWith({
    String? text,
    String? description,
    String? icon,
    Map<String, dynamic>? metadata,
    double? relevanceScore,
    bool? isSelected,
  }) =>
      Suggestion(
        text: text ?? this.text,
        description: description ?? this.description,
        icon: icon ?? this.icon,
        metadata: metadata ?? this.metadata,
        relevanceScore: relevanceScore ?? this.relevanceScore,
        isSelected: isSelected ?? this.isSelected,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Suggestion &&
        other.text == text &&
        other.description == description &&
        other.icon == icon &&
        other.relevanceScore == relevanceScore;
  }

  @override
  int get hashCode =>
      text.hashCode ^
      description.hashCode ^
      icon.hashCode ^
      relevanceScore.hashCode;

  @override
  String toString() => 'Suggestion(text: $text, description: $description, '
      'relevanceScore: $relevanceScore)';
}
