import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/market/market_screen.dart';
import 'package:trading_app/features/home/home_shell.dart';
import 'package:trading_app/features/trading/trading_screens.dart';
import 'package:trading_app/providers/holdings_provider.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/order_provider.dart';
import 'package:trading_app/providers/watchlist_provider.dart';

import '../test_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HiveTestHarness hive;

  setUp(() {
    hive = HiveTestHarness();
  });

  tearDown(() async => hive.close());

  testWidgets('market screen shows API-loaded stocks and live quote fields', (
    tester,
  ) async {
    final market = await createLoadedMarketProvider();
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<MarketProvider>.value(
          value: market,
          child: const Scaffold(body: MarketScreen()),
        ),
      ),
    );

    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Market watch'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('₹3,850.25'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await market.close();
  });

  testWidgets(
    'home navigation opens watchlist, holdings, and order empty states',
    (tester) async {
      final storage = await hive.createStorage();
      final market = await createLoadedMarketProvider();
      final watchlists = WatchlistProvider(storage);
      final holdings = HoldingsProvider(storage);
      final orders = OrderProvider(storage);
      await watchlists.load(symbols: {'TCS', 'RELIANCE'});
      await holdings.load();
      await orders.load();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<MarketProvider>.value(value: market),
            BlocProvider<WatchlistProvider>.value(value: watchlists),
            BlocProvider<HoldingsProvider>.value(value: holdings),
            BlocProvider<OrderProvider>.value(value: orders),
          ],
          child: const MaterialApp(home: HomeShell()),
        ),
      );

      await tester.tap(find.text('Watchlist').last);
      await tester.pump();
      expect(find.text('Watchlists'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);

      await tester.tap(find.text('Holdings'));
      await tester.pump();
      expect(find.text('No holdings yet'), findsOneWidget);

      await tester.tap(find.text('Orders'));
      await tester.pump();
      expect(find.text('No orders yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await market.close();
      await watchlists.close();
      await holdings.close();
      await orders.close();
    },
  );

  testWidgets('ticket displays live price and confirms a successful buy', (
    tester,
  ) async {
    final storage = await hive.createStorage();
    final market = await createLoadedMarketProvider();
    final holdings = HoldingsProvider(storage);
    final orders = OrderProvider(storage);
    await holdings.load();
    await orders.load();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<MarketProvider>.value(value: market),
          BlocProvider<HoldingsProvider>.value(value: holdings),
          BlocProvider<OrderProvider>.value(value: orders),
        ],
        child: const MaterialApp(home: TicketScreen(symbol: 'TCS')),
      ),
    );

    expect(find.text('₹3,850.25'), findsOneWidget);
    expect(find.text('Estimated total'), findsOneWidget);
    await tester.tap(find.text('Buy TCS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Order successful'), findsOneWidget);
    expect(find.text('Buy 1 TCS shares'), findsOneWidget);
    expect(holdings.state.holdings['TCS']?.quantity, 1);
    expect(orders.state.orders, hasLength(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await market.close();
    await holdings.close();
    await orders.close();
  });
}
