import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../models/quote_model.dart';

/// Repository for loading and managing quotes
class QuoteRepository {
  List<Quote>? _cachedQuotes;

  /// Load all quotes from local JSON file
  Future<List<Quote>> loadQuotes() async {
    if (_cachedQuotes != null) {
      return _cachedQuotes!;
    }

    final jsonString = await rootBundle.loadString(AssetPaths.quotesJson);
    final jsonData = json.decode(jsonString) as Map<String, dynamic>;
    final quotesJson = jsonData['quotes'] as List<dynamic>;

    _cachedQuotes = quotesJson
        .map((q) => Quote.fromJson(q as Map<String, dynamic>))
        .toList();

    return _cachedQuotes!;
  }

  /// Get quotes by category
  Future<List<Quote>> getQuotesByCategory(String category) async {
    final quotes = await loadQuotes();
    if (category.toLowerCase() == 'acak') {
      return quotes..shuffle();
    }
    return quotes
        .where((q) => q.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  /// Get a specific quote by ID
  Future<Quote?> getQuoteById(String id) async {
    final quotes = await loadQuotes();
    try {
      return quotes.firstWhere((q) => q.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get random quote that hasn't been completed
  Future<Quote?> getRandomUncompletedQuote(
    String category,
    List<String> completedIds,
  ) async {
    final quotes = await getQuotesByCategory(category);
    final uncompleted = quotes
        .where((q) => !completedIds.contains(q.id))
        .toList();

    if (uncompleted.isEmpty) return null;

    uncompleted.shuffle();
    return uncompleted.first;
  }

  /// Get available categories with count
  Future<Map<String, int>> getCategoriesWithCount() async {
    final quotes = await loadQuotes();
    final categories = <String, int>{};

    for (final quote in quotes) {
      final cat = quote.category;
      categories[cat] = (categories[cat] ?? 0) + 1;
    }

    // Add 'Acak' category with total count
    categories['acak'] = quotes.length;

    return categories;
  }
}
