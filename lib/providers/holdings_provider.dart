import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/holding_model.dart';
import '../services/storage_service.dart';

class HoldingsState {
  final Map<String, Holding> holdings;
  const HoldingsState({this.holdings = const {}});
}

class HoldingsProvider extends Cubit<HoldingsState> {
  HoldingsProvider(this.storage) : super(const HoldingsState());
  final StorageService storage;

  Future<void> load() async {
    emit(HoldingsState(holdings: storage.readHoldings()));
  }

  Future<void> replace(Map<String, Holding> holdings) async {
    emit(HoldingsState(holdings: Map.unmodifiable(holdings)));
    await save();
  }

  Future<void> save() async {
    await storage.saveHoldings(state.holdings);
  }
}
