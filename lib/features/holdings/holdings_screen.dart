import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../providers/market_provider.dart';
import '../../providers/holdings_provider.dart';
import '../../models/holding_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../shared/empty_state.dart';
import '../trading/trading_screens.dart' show openTicket;

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});
  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  String sort = 'P&L';
  bool descending = true;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<HoldingsProvider, HoldingsState>(
    builder: (context, portfolio) => BlocBuilder<MarketProvider, MarketState>(
      builder: (context, market) {
        final rows = portfolio.holdings.values.toList();
        double invested = 0, value = 0;
        for (final h in rows) {
          invested += h.quantity * h.average;
          value += h.quantity * (market.quotes[h.symbol]?.price ?? 0);
        }
        rows.sort((a, b) {
          final result = sort == 'Symbol'
              ? a.symbol.compareTo(b.symbol)
              : _sortValue(
                  a,
                  sort,
                  market,
                ).compareTo(_sortValue(b, sort, market));
          return descending ? -result : result;
        });
        final pnl = value - invested;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 17, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Portfolio',
                      style: TextStyle(
                        color: ink,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TOTAL P&L',
                            style: TextStyle(
                              color: muted,
                              fontSize: 10,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${pnl >= 0 ? '+' : ''}${money(pnl)}',
                            style: TextStyle(
                              color: pnl >= 0 ? green : red,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _stat('Invested', money(invested)),
                              ),
                              Expanded(
                                child: _stat('Current value', money(value)),
                              ),
                              Expanded(
                                child: _stat(
                                  'Return',
                                  invested == 0
                                      ? '0.00%'
                                      : '${(pnl / invested * 100).toStringAsFixed(2)}%',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Your holdings',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        ),
                        DropdownButton<String>(
                          value: sort,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 'P&L', child: Text('P&L')),
                            DropdownMenuItem(
                              value: 'Symbol',
                              child: Text('Symbol'),
                            ),
                            DropdownMenuItem(
                              value: 'Value',
                              child: Text('Value'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => sort = value);
                          },
                        ),
                        IconButton(
                          onPressed: () =>
                              setState(() => descending = !descending),
                          icon: Icon(
                            descending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.pie_chart_outline,
                  title: 'No holdings yet',
                  detail: 'Place a buy order to start building your portfolio.',
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final holding = rows[index];
                  return _HoldingRow(
                    key: ValueKey(holding.symbol),
                    holding: holding,
                    onTap: () => openTicket(context, holding.symbol),
                  );
                }, childCount: rows.length),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        );
      },
    ),
  );
  double _sortValue(Holding holding, String by, MarketState market) {
    if (by == 'Value') {
      return holding.quantity * (market.quotes[holding.symbol]?.price ?? 0);
    }
    return ((market.quotes[holding.symbol]?.price ?? 0) - holding.average) *
        holding.quantity;
  }

  Widget _stat(String label, String val) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: muted, fontSize: 9)),
      const SizedBox(height: 5),
      Text(
        val,
        style: const TextStyle(
          color: ink,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );
}

class _HoldingRow extends StatelessWidget {
  final Holding holding;
  final VoidCallback onTap;
  const _HoldingRow({super.key, required this.holding, required this.onTap});
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<MarketProvider, MarketState>(
    buildWhen: (previous, current) =>
        previous.quotes[holding.symbol] != current.quotes[holding.symbol],
    builder: (context, state) {
      final q = state.quotes[holding.symbol];
      if (q == null) return const SizedBox.shrink();
      final pnl = (q.price - holding.average) * holding.quantity;
      return Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 13, 20, 13),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        holding.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ink,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      '${holding.quantity.toStringAsFixed(0)} shares',
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      money(q.price),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Avg ${money(holding.average)}  ·  Value ${money(q.price * holding.quantity)}',
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                    const Spacer(),
                    Text(
                      '${pnl >= 0 ? '+' : ''}${money(pnl)} (${(pnl / (holding.average * holding.quantity) * 100).toStringAsFixed(2)}%)',
                      style: TextStyle(
                        color: pnl >= 0 ? green : red,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16, thickness: .5),
              ],
            ),
          ),
        ),
      );
    },
  );
}
