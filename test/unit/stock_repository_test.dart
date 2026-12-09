import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trading_app/data/repositories/stock_repository.dart';
import 'package:trading_app/models/stock_model.dart';

import '../test_fixtures.dart';

void main() {
  group('Stock model', () {
    test('parses API fields and serializes them back', () {
      final stock = Stock.fromJson(
        Map<String, dynamic>.from(
          (stockResponse['stocks']! as List).first as Map,
        ),
      );

      expect(stock.symbol, 'TCS');
      expect(stock.name, 'Tata Consultancy Services');
      expect(stock.sector, 'IT');
      expect(stock.ltp, 3850.25);
      expect(stock.previousClose, 3869.0);
      expect(stock.toJson()['company_name'], stock.name);
    });
  });

  group('StockRepository', () {
    test('returns stocks from a successful response', () async {
      final repository = StockRepository(
        client: MockClient(
          (_) async => http.Response(jsonEncode(stockResponse), 200),
        ),
      );
      final result = await repository.fetchStocks();

      expect(result.map((stock) => stock.symbol), ['TCS', 'RELIANCE']);
      repository.dispose();
    });

    test('rejects an unsuccessful response', () async {
      final repository = StockRepository(
        client: MockClient((_) async => http.Response('{"status":false}', 200)),
      );

      await expectLater(repository.fetchStocks(), throwsFormatException);
      repository.dispose();
    });

    test('rejects duplicate symbols', () async {
      final duplicateResponse = Map<String, Object>.of(stockResponse)
        ..['stocks'] = [
          (stockResponse['stocks']! as List).first,
          (stockResponse['stocks']! as List).first,
        ];
      final repository = StockRepository(
        client: MockClient(
          (_) async => http.Response(jsonEncode(duplicateResponse), 200),
        ),
      );

      await expectLater(repository.fetchStocks(), throwsFormatException);
      repository.dispose();
    });
  });
}
