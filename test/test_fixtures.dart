import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:trading_app/data/repositories/stock_repository.dart';
import 'package:trading_app/models/hive_adapters.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/services/mock_market_feed.dart';
import 'package:trading_app/services/storage_service.dart';

const stockResponse = <String, Object>{
  'status': true,
  'status_code': 200,
  'message': '',
  'stocks': [
    {
      'symbol': 'TCS',
      'company_name': 'Tata Consultancy Services',
      'sector': 'IT',
      'ltp': 3850.25,
      'previous_close': 3869.0,
      'change': -18.75,
      'change_percent': -0.48,
      'volume': 850000,
    },
    {
      'symbol': 'RELIANCE',
      'company_name': 'Reliance Industries',
      'sector': 'Energy',
      'ltp': 1450.50,
      'previous_close': 1438.0,
      'change': 12.50,
      'change_percent': 0.87,
      'volume': 1250000,
    },
  ],
};

http.Client successClient() =>
    MockClient((_) async => http.Response(jsonEncode(stockResponse), 200));

class StaticMarketFeed extends MockMarketFeed {
  @override
  void start(void Function(String symbol, Quote quote) onTick) {}
}

Future<MarketProvider> createLoadedMarketProvider() async {
  final provider = MarketProvider(
    repository: StockRepository(client: successClient()),
    feed: StaticMarketFeed(),
  );
  await provider.loadStocks();
  return provider;
}

class HiveTestHarness {
  Directory? directory;

  Future<StorageService> createStorage() async {
    directory = await Directory.systemTemp.createTemp('trading_app_hive_test');
    Hive.init(directory!.path);
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WatchlistAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HoldingAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TradeOrderAdapter());
    final storage = StorageService(initializer: () async {});
    await storage.initialize();
    return storage;
  }

  Future<void> close() async {
    final testDirectory = directory;
    if (testDirectory != null) {
      await Hive.close();
      if (await testDirectory.exists()) {
        await testDirectory.delete(recursive: true);
      }
    }
  }
}
