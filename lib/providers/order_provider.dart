import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/utils/formatters.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';
import '../services/storage_service.dart';
import 'holdings_provider.dart';
import 'market_provider.dart';

class OrderState {
  final List<TradeOrder> orders;
  final double balance;
  const OrderState({this.orders = const [], this.balance = 1000000});
}

class OrderProvider extends Cubit<OrderState> {
  OrderProvider(this.storage) : super(const OrderState());
  final StorageService storage;

  Future<void> load() async {
    emit(OrderState(orders: storage.readOrders(), balance: storage.readBalance()));
  }

  Future<void> _save() async {
    await storage.saveOrders(state.orders);
    await storage.saveBalance(state.balance);
  }

  Future<String?> placeOrder({
    required MarketProvider market,
    required HoldingsProvider holdings,
    required String symbol,
    required String side,
    required int quantity,
  }) async {
    final quote = market.quote(symbol);
    if (quote == null) return 'Price is not available yet';
    final price = quote.price;
    final value = price * quantity;
    final nextHoldings = Map<String, Holding>.of(holdings.state.holdings);
    final held = nextHoldings[symbol];
    var balance = state.balance;
    if (side == 'Buy') {
      if (value > balance) {
        return 'Insufficient balance. Available ${money(balance)}';
      }
      balance -= value;
      if (held == null) {
        nextHoldings[symbol] = Holding(symbol, quantity.toDouble(), price);
      } else {
        final total = held.quantity + quantity;
        nextHoldings[symbol] = Holding(
          symbol,
          total,
          (held.average * held.quantity + value) / total,
        );
      }
    } else {
      if (held == null || quantity > held.quantity) {
        return 'You only hold ${held?.quantity.toStringAsFixed(0) ?? '0'} shares';
      }
      final remaining = held.quantity - quantity;
      if (remaining == 0) {
        nextHoldings.remove(symbol);
      } else {
        nextHoldings[symbol] = Holding(symbol, remaining, held.average);
      }
      balance += value;
    }
    final order = TradeOrder(symbol, side, quantity, price, DateTime.now());
    final nextOrders = [order, ...state.orders];
    final previousHoldings = holdings.state.holdings;
    final previousState = state;
    try {
      await holdings.replace(nextHoldings);
      emit(OrderState(orders: nextOrders, balance: balance));
      await _save();
    } catch (_) {
      await holdings.replace(previousHoldings);
      emit(previousState);
      return 'Could not save the order. Please try again.';
    }
    return null;
  }

  double? latestPrice(String symbol, String side) {
    for (final order in state.orders) {
      if (order.symbol == symbol && order.side == side) return order.price;
    }
    return null;
  }
}
