import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/models/holding_model.dart';
import 'package:trading_app/providers/holdings_provider.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/order_provider.dart';
import 'package:trading_app/providers/watchlist_provider.dart';

import '../test_fixtures.dart';

void main() {
  late HiveTestHarness hive;

  setUp(() async {
    hive = HiveTestHarness();
  });

  tearDown(() async => hive.close());

  test(
    'market Cubit loads API stocks and seeds quotes from API prices',
    () async {
      final market = await createLoadedMarketProvider();

      expect(market.state.status, MarketStatus.loaded);
      expect(market.stock('TCS')?.name, 'Tata Consultancy Services');
      expect(market.quote('TCS')?.price, 3850.25);
      expect(market.quote('TCS')?.previous, 3869.0);

      await market.close();
    },
  );

  test(
    'watchlist Cubit creates, edits, reorders, and persists lists',
    () async {
      final storage = await hive.createStorage();
      final provider = WatchlistProvider(storage);
      await provider.load(symbols: {'TCS', 'RELIANCE'});
      await provider.addWatchlist('Core');
      await provider.addSymbol(1, 'TCS');
      await provider.addSymbol(1, 'RELIANCE');
      await provider.reorder(1, 0, 2);
      await provider.renameWatchlist(1, 'Long term');

      expect(provider.state.watchlists[1].name, 'Long term');
      expect(provider.state.watchlists[1].symbols, ['RELIANCE', 'TCS']);
      expect(storage.readWatchlists()[1].symbols, ['RELIANCE', 'TCS']);
      await provider.close();
    },
  );

  test('watchlist Cubit does not delete the last list', () async {
    final provider = WatchlistProvider(await hive.createStorage());
    await provider.load();
    await provider.removeWatchlist(0);

    expect(provider.state.watchlists, hasLength(1));
    await provider.close();
  });

  test('holdings Cubit persists replacement holdings', () async {
    final storage = await hive.createStorage();
    final provider = HoldingsProvider(storage);
    await provider.replace({'TCS': Holding('TCS', 3, 3850.25)});
    final restored = HoldingsProvider(storage);
    await restored.load();

    expect(restored.state.holdings['TCS']?.quantity, 3);
    expect(restored.state.holdings['TCS']?.average, 3850.25);
    await provider.close();
    await restored.close();
  });

  test(
    'order Cubit buys, averages cost, blocks oversell, then closes holding',
    () async {
      final storage = await hive.createStorage();
      final market = await createLoadedMarketProvider();
      final holdings = HoldingsProvider(storage);
      final orders = OrderProvider(storage);
      await holdings.load();
      await orders.load();

      expect(
        await orders.placeOrder(
          market: market,
          holdings: holdings,
          symbol: 'TCS',
          side: 'Buy',
          quantity: 2,
        ),
        isNull,
      );
      expect(holdings.state.holdings['TCS']?.quantity, 2);
      expect(holdings.state.holdings['TCS']?.average, 3850.25);
      expect(orders.state.balance, closeTo(1000000 - 7700.50, .001));

      expect(
        await orders.placeOrder(
          market: market,
          holdings: holdings,
          symbol: 'TCS',
          side: 'Sell',
          quantity: 3,
        ),
        contains('only hold 2'),
      );
      expect(holdings.state.holdings['TCS']?.quantity, 2);

      expect(
        await orders.placeOrder(
          market: market,
          holdings: holdings,
          symbol: 'TCS',
          side: 'Sell',
          quantity: 2,
        ),
        isNull,
      );
      expect(holdings.state.holdings, isEmpty);
      expect(orders.state.orders, hasLength(2));
      expect(orders.state.balance, closeTo(1000000, .001));

      await market.close();
      await holdings.close();
      await orders.close();
    },
  );

  test('order Cubit blocks a buy above the wallet balance', () async {
    final storage = await hive.createStorage();
    final market = await createLoadedMarketProvider();
    final holdings = HoldingsProvider(storage);
    final orders = OrderProvider(storage);
    await holdings.load();
    await orders.load();

    final error = await orders.placeOrder(
      market: market,
      holdings: holdings,
      symbol: 'TCS',
      side: 'Buy',
      quantity: 1000000,
    );

    expect(error, contains('Insufficient balance'));
    expect(orders.state.orders, isEmpty);
    expect(holdings.state.holdings, isEmpty);
    await market.close();
    await holdings.close();
    await orders.close();
  });
}
