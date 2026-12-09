import 'package:hive_flutter/hive_flutter.dart';

import '../models/holding_model.dart';
import '../models/hive_adapters.dart';
import '../models/order_model.dart';
import '../models/watchlist_model.dart';

class StorageService {
  StorageService({Future<void> Function()? initializer})
    : _initializer = initializer ?? _initializeHiveFlutter;

  final Future<void> Function() _initializer;
  static const _watchlistsBoxName = 'watchlists';
  static const _holdingsBoxName = 'holdings';
  static const _ordersBoxName = 'orders';
  static const _settingsBoxName = 'settings';

  late final Box<Watchlist> _watchlists;
  late final Box<Holding> _holdings;
  late final Box<TradeOrder> _orders;
  late final Box<dynamic> _settings;

  Future<void> initialize() async {
    await _initializer();
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WatchlistAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HoldingAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TradeOrderAdapter());
    _watchlists = await Hive.openBox<Watchlist>(_watchlistsBoxName);
    _holdings = await Hive.openBox<Holding>(_holdingsBoxName);
    _orders = await Hive.openBox<TradeOrder>(_ordersBoxName);
    _settings = await Hive.openBox<dynamic>(_settingsBoxName);
  }

  static Future<void> _initializeHiveFlutter() => Hive.initFlutter();

  List<Watchlist> readWatchlists() =>
      _watchlists.values.toList(growable: false);
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    await _watchlists.clear();
    await _watchlists.putAll({
      for (var i = 0; i < watchlists.length; i++) i: watchlists[i],
    });
  }

  Map<String, Holding> readHoldings() => {
    for (final holding in _holdings.values) holding.symbol: holding,
  };
  Future<void> saveHoldings(Map<String, Holding> holdings) async {
    await _holdings.clear();
    await _holdings.putAll(holdings);
  }

  List<TradeOrder> readOrders() => _orders.values.toList(growable: false);
  Future<void> saveOrders(List<TradeOrder> orders) async {
    await _orders.clear();
    await _orders.putAll({
      for (var i = 0; i < orders.length; i++) i: orders[i],
    });
  }

  double readBalance() =>
      (_settings.get('balance') as num?)?.toDouble() ?? 1000000;
  Future<void> saveBalance(double balance) => _settings.put('balance', balance);
}
