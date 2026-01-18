import 'package:equatable/equatable.dart';

/// Quote entity representing a cryptogram puzzle
class Quote extends Equatable {
  /// Unique identifier
  final String id;

  /// Quote text to be encrypted
  final String text;

  /// Author of the quote
  final String author;

  /// Category (pahlawan, motivasi, pendidikan, persahabatan, cinta)
  final String category;

  /// Difficulty level (1=Easy, 2=Medium, 3=Hard)
  final int difficulty;

  const Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.category,
    required this.difficulty,
  });

  /// Create Quote from JSON map
  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String,
      text: json['text'] as String,
      author: json['author'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as int,
    );
  }

  /// Convert Quote to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'author': author,
      'category': category,
      'difficulty': difficulty,
    };
  }

  @override
  List<Object?> get props => [id, text, author, category, difficulty];
}
