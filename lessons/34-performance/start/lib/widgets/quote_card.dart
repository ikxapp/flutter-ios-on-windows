import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';

class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  // Created once here, not in build: every rebuild would download again.
  late Future<Quote> _quote = _fetch();

  Future<Quote> _fetch() =>
      fetchQuoteOfTheDay().timeout(const Duration(seconds: 10));

  void _retry() {
    setState(() {
      _quote = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Quote>(
          future: _quote,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  const Icon(Icons.cloud_off),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.quoteFailed)),
                  TextButton(onPressed: _retry, child: Text(l10n.retry)),
                ],
              );
            }
            final quote = snapshot.requireData;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isChinese ? quote.zh ?? quote.text : quote.text,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
                Text('- ${quote.author}'),
              ],
            );
          },
        ),
      ),
    );
  }
}
