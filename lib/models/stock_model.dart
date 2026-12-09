class Stock {
  final String symbol;
  final String name;
  final String sector;
  final double ltp;
  final double previousClose;
  final double change;
  final double changePercent;
  final int volume;

  const Stock({
    required this.symbol,
    required this.name,
    required this.sector,
    required this.ltp,
    required this.previousClose,
    required this.change,
    required this.changePercent,
    required this.volume,
  });

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
    symbol: json['symbol'] as String,
    name: json['company_name'] as String,
    sector: json['sector'] as String,
    ltp: (json['ltp'] as num).toDouble(),
    previousClose: (json['previous_close'] as num).toDouble(),
    change: (json['change'] as num).toDouble(),
    changePercent: (json['change_percent'] as num).toDouble(),
    volume: (json['volume'] as num).toInt(),
  );

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'company_name': name,
    'sector': sector,
    'ltp': ltp,
    'previous_close': previousClose,
    'change': change,
    'change_percent': changePercent,
    'volume': volume,
  };
}
