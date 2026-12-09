# Trading App

A Flutter trading dashboard demo with API-loaded stock data, a simulated live price feed, persistent watchlists and holdings, and market buy/sell orders.

# Preview APP:

Video: 


https://github.com/user-attachments/assets/92419873-d21b-4ff2-811e-64469c048815



Images:


<img width="206" height="622" alt="Screenshot iPhone 18 Pro 09-12-2026 at 2 48 29 PM" src="https://github.com/user-attachments/assets/117bbd99-c9f8-416d-98d1-1182250c8028" />
<img width="206" height="622" alt="Screenshot iPhone 18 Pro 09-12-2026 at 2 48 24 PM" src="https://github.com/user-attachments/assets/8a6ab57e-2e76-406d-b15d-d9bdb73b68a3" />
<img width="206" height="622" alt="Screenshot iPhone 18 Pro 09-12-2026 at 2 48 15 PM" src="https://github.com/user-attachments/assets/8245cbd4-b95c-4af2-bba6-abad677d9403" />
<img width="206" height="622" alt="Screenshot iPhone 18 Pro 09-12-2026 at 2 48 10 PM" src="https://github.com/user-attachments/assets/7917d8ec-92d9-4417-a8d3-f820b418d621" />


## Features

- **Market overview:** Loads the available stocks from the Beeceptor endpoint and displays live price, price change, and percentage change.
- **Simulated live feed:** Starts from each stock's API-provided LTP and emits price ticks every 500 ms. This is mock data and does not place real trades.
- **Watchlists:** Create, rename, and delete watchlists; add stocks from the available stock picker; reorder or remove stocks.
- **Trading ticket:** Open a Buy/Sell ticket for a stock, see the changing LTP, enter a whole-number quantity, and submit against the in-memory wallet and holdings.
- **Holdings:** View quantities, average cost, current value, and live P&L. Sort by P&L, symbol, or value.
- **Order history:** View simulated orders and their execution prices.
- **Local persistence:** Watchlists, holdings, wallet balance, and order history are saved in typed Hive boxes and restored on startup.

## Stock data

The app requests stock data from:

```text
https://stock.free.beeceptor.com/live_stock
```

The response is parsed by `StockRepository` into `Stock` models. When the request fails or returns an invalid response, the app uses the sample stocks in `lib/data/mock_market_data.dart` and displays a fallback notice. Android internet access is declared in the app manifest.

After loading, `MockMarketFeed` simulates price changes using the API's `ltp` and `previous_close` as its starting values. The feed is shared by market rows, watchlists, holdings, and the order ticket.

## Architecture

```text
lib/
├── core/                  # Theme, colors, and formatting helpers
├── data/                  # Fallback stock data and stock API repository
├── features/              # Market, watchlist, trading, holdings, and shared UI
├── models/                # Stock, holding, order, and watchlist models
├── providers/              # Market, watchlist, holdings, and order Cubits
├── services/               # Simulated market feed and local storage
└── main.dart               # App setup and Cubit providers
```

State is managed with `flutter_bloc`. `MarketProvider` owns the stock list and quotes; `WatchlistProvider`, `HoldingsProvider`, and `OrderProvider` own their respective app state. `StorageService` initializes Hive, registers adapters for the persisted models, and stores watchlists, holdings, orders, and wallet settings in separate boxes.

## Run locally

Install the Flutter SDK, then run:

```sh
flutter pub get
flutter run
```

To run static analysis and widget tests:

```sh
flutter analyze
flutter test
```

## Dependencies

- `flutter_bloc` for Cubit state management
- `http` for the stock API request
- `hive_flutter` for typed local persistence
