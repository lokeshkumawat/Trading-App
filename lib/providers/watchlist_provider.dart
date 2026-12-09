import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/mock_market_data.dart';
import '../models/watchlist_model.dart';
import '../services/storage_service.dart';

class WatchlistState {
  final List<Watchlist> watchlists;
  const WatchlistState({this.watchlists = const []});
}

class WatchlistProvider extends Cubit<WatchlistState> {
  WatchlistProvider(this.storage) : super(const WatchlistState());
  final StorageService storage;

  Future<void> load({Set<String>? symbols}) async {
    final validSymbols = symbols ?? fallbackStocks.map((stock) => stock.symbol).toSet();
    final saved = storage.readWatchlists();
    final lists = saved.map((watchlist) => Watchlist(
      watchlist.name,
      watchlist.symbols.where(validSymbols.contains).toList(),
    )).toList();
    emit(WatchlistState(watchlists: lists.isEmpty
        ? [Watchlist('My Watchlist', ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'])]
        : lists));
    if (lists.isEmpty) await _save();
  }

  Future<void> retainSymbols(Set<String> symbols) async {
    final filtered = state.watchlists
        .map(
          (watchlist) => Watchlist(
            watchlist.name,
            watchlist.symbols.where(symbols.contains).toList(),
          ),
        )
        .toList();
    await _update(filtered);
  }

  Future<void> _save() async {
    await storage.saveWatchlists(state.watchlists);
  }

  Future<void> _update(List<Watchlist> lists) async {
    emit(WatchlistState(watchlists: lists));
    await _save();
  }

  Future<void> addWatchlist(String name) =>
      _update([...state.watchlists, Watchlist(name, [])]);
  Future<void> removeWatchlist(int index) async {
    if (state.watchlists.length <= 1) return;
    final lists = [...state.watchlists]..removeAt(index);
    await _update(lists);
  }

  Future<void> renameWatchlist(int index, String name) async {
    final lists = state.watchlists
        .map((w) => Watchlist(w.name, [...w.symbols]))
        .toList();
    lists[index].name = name;
    await _update(lists);
  }

  Future<void> addSymbol(int index, String symbol) async {
    final lists = state.watchlists
        .map((w) => Watchlist(w.name, [...w.symbols]))
        .toList();
    if (!lists[index].symbols.contains(symbol)) {
      lists[index].symbols.add(symbol);
      await _update(lists);
    }
  }

  Future<void> removeSymbol(int index, String symbol) async {
    final lists = state.watchlists
        .map((w) => Watchlist(w.name, [...w.symbols]))
        .toList();
    lists[index].symbols.remove(symbol);
    await _update(lists);
  }

  Future<void> reorder(int index, int from, int to) async {
    final lists = state.watchlists
        .map((w) => Watchlist(w.name, [...w.symbols]))
        .toList();
    final symbols = lists[index].symbols;
    if (to > from) to--;
    final item = symbols.removeAt(from);
    symbols.insert(to, item);
    await _update(lists);
  }
}
