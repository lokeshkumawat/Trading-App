import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'providers/market_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/holdings_provider.dart';
import 'providers/order_provider.dart';
import 'data/repositories/stock_repository.dart';
import 'services/mock_market_feed.dart';
import 'services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.initialize();
  final watchlists = WatchlistProvider(storage);
  final holdings = HoldingsProvider(storage);
  final orders = OrderProvider(storage);
  final market = MarketProvider(
    repository: StockRepository(),
    feed: MockMarketFeed(),
  );
  await Future.wait([watchlists.load(), holdings.load(), orders.load()]);
  runApp(
    TradingApp(
      market: market,
      watchlists: watchlists,
      holdings: holdings,
      orders: orders,
    ),
  );
}

class TradingApp extends StatelessWidget {
  final MarketProvider market;
  final WatchlistProvider watchlists;
  final HoldingsProvider holdings;
  final OrderProvider orders;
  const TradingApp({
    super.key,
    required this.market,
    required this.watchlists,
    required this.holdings,
    required this.orders,
  });
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<MarketProvider>.value(value: market),
      BlocProvider<WatchlistProvider>.value(value: watchlists),
      BlocProvider<HoldingsProvider>.value(value: holdings),
      BlocProvider<OrderProvider>.value(value: orders),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Northstar',
      theme: appTheme(),
      home: const AppBootstrap(),
    ),
  );
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});
  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  @override
  void initState() {
    super.initState();
    _loadStocks();
  }

  Future<void> _loadStocks() async {
    final market = context.read<MarketProvider>();
    await market.loadStocks();
    if (!mounted) return;
    await context.read<WatchlistProvider>().retainSymbols(
      market.state.stocks.map((stock) => stock.symbol).toSet(),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarketProvider, MarketState>(
        builder: (context, state) {
          if (state.status == MarketStatus.loading ||
              state.status == MarketStatus.initial) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state.status == MarketStatus.error) {
            return Scaffold(
              body: Center(child: Text(state.error ?? 'Unable to load stocks')),
            );
          }
          return const HomeShell();
        },
      );
}
