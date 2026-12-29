import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote.dart';

// Practice data for tutorials, served by kxbuild.net.
const quotesUrl = 'https://www.kxbuild.net/static/tutorial/quotes.json';

/// Downloads all quotes and picks one for today: the same one all day long.
Future<Quote> fetchQuoteOfTheDay() async {
  final response = await http.get(Uri.parse(quotesUrl));
  if (response.statusCode != 200) {
    throw Exception('Could not load quotes (${response.statusCode})');
  }
  final list = jsonDecode(response.body) as List;
  final quotes = [
    for (final item in list) Quote.fromJson(item as Map<String, dynamic>),
  ];
  final today = DateTime.now();
  final dayOfYear = today.difference(DateTime(today.year)).inDays;
  return quotes[dayOfYear % quotes.length];
}
