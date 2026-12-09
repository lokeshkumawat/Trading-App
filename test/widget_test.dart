import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:trading_app/models/holding_model.dart';
import 'package:trading_app/models/hive_adapters.dart';
import 'package:trading_app/models/order_model.dart';
import 'package:trading_app/models/watchlist_model.dart';
import 'package:trading_app/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory hiveDirectory;

  setUp(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('trading_hive_test');
    Hive.init(hiveDirectory.path);
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WatchlistAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HoldingAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TradeOrderAdapter());
  });

  tearDown(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test('stores and restores typed trading models', () async {
    final storage = StorageService(initializer: () async {});
    await storage.initialize();
    await storage.saveWatchlists([
      Watchlist('Core', ['TCS']),
    ]);
    await storage.saveHoldings({'TCS': Holding('TCS', 2, 3850.25)});
    await storage.saveOrders([
      TradeOrder('TCS', 'Buy', 2, 3850.25, DateTime.utc(2026, 1, 1)),
    ]);
    await storage.saveBalance(25000);

    expect(storage.readWatchlists().single.symbols, ['TCS']);
    expect(storage.readHoldings()['TCS']?.quantity, 2);
    expect(storage.readOrders().single.price, 3850.25);
    expect(storage.readBalance(), 25000);
  });
}
