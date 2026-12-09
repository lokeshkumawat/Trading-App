class TradeOrder {
  final String symbol;
  final String side;
  final int quantity;
  final double price;
  final DateTime time;
  TradeOrder(this.symbol, this.side, this.quantity, this.price, this.time);
}
