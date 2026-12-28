import 'package:flutter/material.dart';

import '../models/quote.dart';
import '../services/quote_service.dart';

class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final quote = await fetchQuoteOfTheDay();
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      debugPrint('Quote failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    if (quote == null) return const SizedBox.shrink();
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quote.text,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8),
            Text('- ${quote.author}'),
          ],
        ),
      ),
    );
  }
}
