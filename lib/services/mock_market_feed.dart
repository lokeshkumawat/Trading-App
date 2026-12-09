import 'dart:async';
import 'dart:math';

import '../models/stock_model.dart';

class Quote {
  final double price;
  final double previous;
  final int revision;

  const Quote(this.price, this.previous, this.revision);

  double get change => price - previous;
  double get percent => previous == 0 ? 0 : change / previous * 100;
}

/// Simulates continuous price updates, initialized with the API's latest LTPs.
class MockMarketFeed {
  static const tickInterval = Duration(milliseconds: 500);
  final _random = Random();
  final Map<String, Quote> quotes = {};
  Timer? _timer;
  int _revision = 0;

  void initialize(List<Stock> stocks) {
    quotes
      ..clear()
      ..addEntries(
        stocks.map(
          (stock) =>
              MapEntry(stock.symbol, Quote(stock.ltp, stock.previousClose, 0)),
        ),
      );
  }

  void start(void Function(String symbol, Quote quote) onTick) {
    _timer?.cancel();
    _timer = Timer.periodic(tickInterval, (_) {
      if (quotes.isEmpty) return;
      final changed = <MapEntry<String, Quote>>[];
      for (var i = 0; i < 2; i++) {
        final symbol = quotes.keys.elementAt(_random.nextInt(quotes.length));
        final old = quotes[symbol]!;
        final delta = (_random.nextDouble() - .48) * old.price * .0015;
        final next = Quote(max(.01, old.price + delta), old.price, ++_revision);
        quotes[symbol] = next;
        changed.add(MapEntry(symbol, next));
      }
      for (final entry in changed) {
        onTick(entry.key, entry.value);
      }
    });
  }

  void dispose() => _timer?.cancel();
}
