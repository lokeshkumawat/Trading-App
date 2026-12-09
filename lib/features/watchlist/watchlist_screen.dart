import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../providers/market_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../shared/empty_state.dart';
import '../shared/table_header.dart';
import '../trading/trading_screens.dart' show openTicket;
import '../market/market_screen.dart' show QuoteRow;

class WatchlistsScreen extends StatefulWidget {
  const WatchlistsScreen({super.key});
  @override
  State<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends State<WatchlistsScreen> {
  int selected = 0;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<WatchlistProvider, WatchlistState>(
    builder: (context, portfolio) {
      if (portfolio.watchlists.isEmpty) return const SizedBox.shrink();
      if (selected >= portfolio.watchlists.length) {
        selected = portfolio.watchlists.length - 1;
      }
      final watchlist = portfolio.watchlists[selected];
      final portfolioProvider = context.read<WatchlistProvider>();
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 11),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Watchlists',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _create,
                  icon: const Icon(Icons.add_circle_outline, color: ink),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 43,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, i) => ChoiceChip(
                label: Text(portfolio.watchlists[i].name),
                selected: selected == i,
                onSelected: (_) => setState(() => selected = i),
              ),
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemCount: portfolio.watchlists.length,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 5, 12, 2),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Drag to reorder',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ),
                IconButton(
                  tooltip: 'Rename watchlist',
                  onPressed: _rename,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
                IconButton(
                  tooltip: 'Delete watchlist',
                  onPressed: portfolio.watchlists.length > 1
                      ? () {
                          portfolioProvider.removeWatchlist(selected);
                          setState(() => selected = 0);
                        }
                      : null,
                  icon: const Icon(Icons.delete_outline, size: 19),
                ),
                IconButton(
                  tooltip: 'Add stocks',
                  onPressed: _addStocks,
                  icon: const Icon(Icons.playlist_add, size: 21),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: TableHeader(),
          ),
          Expanded(
            child: watchlist.symbols.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_border,
                    title: 'Nothing on this list yet',
                    detail: 'Add stocks to keep an eye on their live prices.',
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: 10),
                    itemCount: watchlist.symbols.length,
                    // ignore: deprecated_member_use
                    onReorder: (a, b) =>
                        portfolioProvider.reorder(selected, a, b),
                    itemBuilder: (context, i) {
                      final symbol = watchlist.symbols[i];
                      return QuoteRow(
                        key: ValueKey(symbol),
                        symbol: symbol,
                        onTap: () => openTicket(context, symbol),
                        trailing: IconButton(
                          onPressed: () =>
                              portfolioProvider.removeSymbol(selected, symbol),
                          icon: const Icon(Icons.close, size: 17, color: muted),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );
  Future<void> _create() async {
    final name = await _nameDialog(context, 'New watchlist', 'Create');
    if (name != null && name.trim().isNotEmpty) {
      // ignore: use_build_context_synchronously
      final provider = context.read<WatchlistProvider>();
      await provider.addWatchlist(name.trim());
      setState(() => selected = provider.state.watchlists.length - 1);
    }
  }

  Future<void> _rename() async {
    final name = await _nameDialog(
      context,
      'Rename watchlist',
      'Save',
      initial: context
          .read<WatchlistProvider>()
          .state
          .watchlists[selected]
          .name,
    );
    if (name != null && name.trim().isNotEmpty) {
      // ignore: use_build_context_synchronously
      context.read<WatchlistProvider>().renameWatchlist(selected, name.trim());
    }
  }

  Future<void> _addStocks() async {
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StockPicker(
        already: context
            .read<WatchlistProvider>()
            .state
            .watchlists[selected]
            .symbols,
      ),
    );
    if (picked != null)
      // ignore: curly_braces_in_flow_control_structures
      for (final symbol in picked) {
        // ignore: use_build_context_synchronously
        context.read<WatchlistProvider>().addSymbol(selected, symbol);
      }
  }
}

Future<String?> _nameDialog(
  BuildContext context,
  String title,
  String action, {
  String initial = '',
}) async {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 24,
        decoration: const InputDecoration(hintText: 'Name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(action),
        ),
      ],
    ),
  );
}

class StockPicker extends StatefulWidget {
  final List<String> already;
  const StockPicker({super.key, required this.already});
  @override
  State<StockPicker> createState() => _StockPickerState();
}

class _StockPickerState extends State<StockPicker> {
  final selected = <String>{};
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarketProvider, MarketState>(
        builder: (context, market) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .78,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Add stocks',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, selected.toList()),
                        child: Text('Add ${selected.length}'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final stock in market.stocks)
                        CheckboxListTile(
                          value: selected.contains(stock.symbol),
                          onChanged: widget.already.contains(stock.symbol)
                              ? null
                              : (v) => setState(
                                  () => v!
                                      ? selected.add(stock.symbol)
                                      : selected.remove(stock.symbol),
                                ),
                          title: Text(stock.symbol),
                          subtitle: Text(stock.name),
                          secondary: Text(
                            money(
                              market.quotes[stock.symbol]?.price ?? stock.ltp,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
