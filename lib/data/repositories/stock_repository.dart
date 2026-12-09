import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/stock_model.dart';
import '../mock_market_data.dart';

class StockRepository {
  StockRepository({http.Client? client}) : _client = client ?? http.Client();

  static final _endpoint = Uri.parse(
    'https://stock.free.beeceptor.com/live_stock',
  );
  final http.Client _client;

  Future<List<Stock>> fetchStocks() async {
    final response = await _client
        .get(_endpoint)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Stock service returned ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['status'] != true || decoded['status_code'] != 200) {
      throw const FormatException(
        'Stock service reported an unsuccessful response',
      );
    }
    final values = decoded['stocks'] as List<dynamic>;
    final stocks = values
        .map((value) => Stock.fromJson(value as Map<String, dynamic>))
        .toList(growable: false);
    if (stocks.isEmpty) {
      throw const FormatException('Stock service returned no stocks');
    }
    final symbols = stocks.map((stock) => stock.symbol.trim()).toSet();
    if (symbols.length != stocks.length ||
        stocks.any((stock) => stock.symbol.trim().isEmpty)) {
      throw const FormatException(
        'Stock service returned duplicate or empty symbols',
      );
    }
    return stocks;
  }

  List<Stock> get fallback => fallbackStocks;

  void dispose() => _client.close();
}
