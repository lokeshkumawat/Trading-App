import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/stock_repository.dart';
import '../models/stock_model.dart';
import '../services/mock_market_feed.dart';

enum MarketStatus { initial, loading, loaded, error }

class MarketState {
  final MarketStatus status;
  final List<Stock> stocks;
  final Map<String, Quote> quotes;
  final String? error;

  const MarketState({
    this.status = MarketStatus.initial,
    this.stocks = const [],
    this.quotes = const {},
    this.error,
  });

  MarketState copyWith({
    MarketStatus? status,
    List<Stock>? stocks,
    Map<String, Quote>? quotes,
    String? error,
  }) => MarketState(
    status: status ?? this.status,
    stocks: stocks ?? this.stocks,
    quotes: quotes ?? this.quotes,
    error: error,
  );
}

class MarketProvider extends Cubit<MarketState> {
  MarketProvider({required this.repository, required this.feed})
    : super(const MarketState());

  final StockRepository repository;
  final MockMarketFeed feed;

  Future<void> loadStocks() async {
    emit(state.copyWith(status: MarketStatus.loading));
    try {
      final stocks = await repository.fetchStocks();
      _startFeed(stocks);
    } catch (error) {
      final stocks = repository.fallback;
      _startFeed(stocks);
      emit(
        MarketState(
          status: MarketStatus.loaded,
          stocks: stocks,
          quotes: Map.unmodifiable(feed.quotes),
          error: 'Could not reach live stock API; showing sample stocks.',
        ),
      );
    }
  }

  void _startFeed(List<Stock> stocks) {
    feed.initialize(stocks);
    emit(
      MarketState(
        status: MarketStatus.loaded,
        stocks: stocks,
        quotes: Map.unmodifiable(feed.quotes),
      ),
    );
    feed.start((symbol, quote) {
      final quotes = Map<String, Quote>.of(state.quotes)..[symbol] = quote;
      emit(state.copyWith(quotes: Map.unmodifiable(quotes)));
    });
  }

  Stock? stock(String symbol) {
    for (final stock in state.stocks) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  Quote? quote(String symbol) => state.quotes[symbol];

  @override
  Future<void> close() async {
    feed.dispose();
    repository.dispose();
    await super.close();
  }
}
