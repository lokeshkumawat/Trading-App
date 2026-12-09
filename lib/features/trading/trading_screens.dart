import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../providers/market_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/holdings_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../shared/empty_state.dart';
import '../../core/utils/symbol_color.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<OrderProvider, OrderState>(
    builder: (context, portfolio) => Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Orders',
              style: TextStyle(
                color: ink,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Expanded(
          child: portfolio.orders.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  detail: 'Your completed trades will show up here.',
                )
              : ListView.builder(
                  itemCount: portfolio.orders.length,
                  itemBuilder: (context, i) {
                    final o = portfolio.orders[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (o.side == 'Buy' ? green : red)
                            .withValues(alpha: .1),
                        child: Icon(
                          o.side == 'Buy' ? Icons.south_west : Icons.north_east,
                          color: o.side == 'Buy' ? green : red,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        '${o.side} ${o.symbol}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${o.quantity} shares · ${o.time.toLocal().toString().substring(0, 16)}',
                      ),
                      trailing: Text(
                        money(o.price * o.quantity),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

void openTicket(BuildContext context, String symbol) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => TicketScreen(symbol: symbol)),
);

class TicketScreen extends StatefulWidget {
  final String symbol;
  const TicketScreen({super.key, required this.symbol});
  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final quantityController = TextEditingController(text: '1');
  String side = 'Buy';
  String? error;
  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Place order',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: BlocBuilder<MarketProvider, MarketState>(
      builder: (context, market) {
        final price = market.quotes[widget.symbol]?.price ?? 0;
        final qty = int.tryParse(quantityController.text) ?? 0;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: symbolColor(widget.symbol).withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.symbol[0],
                      style: TextStyle(
                        color: symbolColor(widget.symbol),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: ink,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          context
                                  .read<MarketProvider>()
                                  .stock(widget.symbol)
                                  ?.name ??
                              widget.symbol,
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'LIVE LTP',
                        style: TextStyle(color: muted, fontSize: 9),
                      ),
                      Text(
                        money(price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'ORDER TYPE',
              style: TextStyle(
                fontSize: 10,
                color: muted,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE9EDF0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  for (final s in ['Buy', 'Sell'])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => side = s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: side == s
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            s,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: side == s
                                  ? (s == 'Buy' ? green : red)
                                  : muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'QUANTITY',
              style: TextStyle(
                fontSize: 10,
                color: muted,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => error = null),
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixText: 'Shares',
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error!,
                  style: const TextStyle(color: red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _ticketLine('Market price', money(price)),
                  const SizedBox(height: 11),
                  _ticketLine(
                    'Available balance',
                    money(context.watch<OrderProvider>().state.balance),
                  ),
                  const Divider(height: 23),
                  _ticketLine(
                    'Estimated total',
                    money(qty > 0 ? qty * price : 0),
                    strong: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: side == 'Buy'
                    ? const Color(0xFF14735D)
                    : const Color(0xFFC94B54),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onPressed: () => _submit(qty),
              child: Text(
                '$side ${widget.symbol}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Market order executes at the live price when submitted.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ],
        );
      },
    ),
  );
  Widget _ticketLine(String a, String b, {bool strong = false}) => Row(
    children: [
      Text(
        a,
        style: TextStyle(
          color: strong ? ink : muted,
          fontSize: strong ? 13 : 11,
          fontWeight: strong ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
      const Spacer(),
      Text(
        b,
        style: TextStyle(
          color: ink,
          fontSize: strong ? 15 : 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
  Future<void> _submit(int qty) async {
    if (qty <= 0) {
      setState(() => error = 'Enter a whole quantity greater than zero');
      return;
    }
    final issue = await context.read<OrderProvider>().placeOrder(
      market: context.read<MarketProvider>(),
      holdings: context.read<HoldingsProvider>(),
      symbol: widget.symbol,
      side: side,
      quantity: qty,
    );
    if (issue != null) {
      setState(() => error = issue);
      return;
    }
    Navigator.pushReplacement(
      // ignore: use_build_context_synchronously
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmationScreen(
          symbol: widget.symbol,
          side: side,
          quantity: qty,
          price:
              context.read<OrderProvider>().latestPrice(widget.symbol, side) ??
              0,
        ),
      ),
    );
  }
}

class ConfirmationScreen extends StatelessWidget {
  final String symbol;
  final String side;
  final int quantity;
  final double price;

  const ConfirmationScreen({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F4EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: green, size: 32),
              ),
              const SizedBox(height: 18),
              const Text(
                'Order successful',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                '$side $quantity $symbol shares',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _line('Execution price', money(price)),
                    const SizedBox(height: 10),
                    _line('Order value', money(price * quantity)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Back to markets'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _line(String label, String value) => Row(
    children: [
      Text(label, style: const TextStyle(color: muted, fontSize: 12)),
      const Spacer(),
      Text(
        value,
        style: const TextStyle(
          color: ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
