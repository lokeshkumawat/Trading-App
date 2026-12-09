import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../providers/market_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../shared/table_header.dart';
import '../trading/trading_screens.dart' show openTicket;
import '../../core/utils/symbol_color.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<MarketProvider, MarketState>(
    builder: (context, market) => CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _greetingFor(DateTime.now()),
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none,
                        size: 19,
                        color: ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                const Text(
                  'Markets',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                if (market.error != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    market.error!,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 17),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: const Color(0xFF123B35),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.circle, color: Color(0xFF62D7A2), size: 8),
                          SizedBox(width: 7),
                          Text(
                            'NIFTY 50',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '24,768.35',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        '+182.75  (+0.74%)  Today',
                        style: TextStyle(
                          color: Color(0xFF72D9A7),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _miniIndex('SENSEX', '81,086.21', '+0.62%'),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _miniIndex(
                              'BANK NIFTY',
                              '56,134.80',
                              '+0.48%',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 21),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Market watch',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: ink,
                        ),
                      ),
                    ),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                const TableHeader(),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => QuoteRow(
              symbol: market.stocks[i].symbol,
              onTap: () => openTicket(context, market.stocks[i].symbol),
            ),
            childCount: market.stocks.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    ),
  );
  Widget _miniIndex(String name, String value, String change) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      Text(
        change,
        style: const TextStyle(color: Color(0xFF72D9A7), fontSize: 11),
      ),
    ],
  );
}

String _greetingFor(DateTime dateTime) {
  final hour = dateTime.hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class QuoteRow extends StatelessWidget {
  final String symbol;
  final VoidCallback? onTap;
  final Widget? trailing;
  const QuoteRow({super.key, required this.symbol, this.onTap, this.trailing});
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<MarketProvider, MarketState>(
    buildWhen: (previous, current) =>
        previous.quotes[symbol] != current.quotes[symbol] ||
        previous.stocks != current.stocks,
    builder: (context, state) {
      final stock = context.read<MarketProvider>().stock(symbol);
      final quote = state.quotes[symbol];
      if (stock == null || quote == null) return const SizedBox.shrink();
      final positive = quote.change >= 0;
      return Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF0F2F4))),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: symbolColor(symbol).withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    symbol.substring(0, 1),
                    style: TextStyle(
                      color: symbolColor(symbol),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        symbol,
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        stock.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(quote.price),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${positive ? '+' : ''}${money(quote.change)}',
                      style: TextStyle(
                        color: positive ? green : red,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Container(
                  width: 68,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: (positive ? green : red).withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${positive ? '+' : ''}${quote.percent.toStringAsFixed(2)}%',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: positive ? green : red,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 7), trailing!],
              ],
            ),
          ),
        ),
      );
    },
  );
}
