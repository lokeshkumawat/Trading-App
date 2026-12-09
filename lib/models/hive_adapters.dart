import 'package:hive/hive.dart';

import 'holding_model.dart';
import 'order_model.dart';
import 'watchlist_model.dart';

class WatchlistAdapter extends TypeAdapter<Watchlist> {
  @override
  final int typeId = 1;

  @override
  Watchlist read(BinaryReader reader) => Watchlist(
        reader.readString(),
        reader.readStringList(),
      );

  @override
  void write(BinaryWriter writer, Watchlist obj) {
    writer.writeString(obj.name);
    writer.writeStringList(obj.symbols);
  }
}

class HoldingAdapter extends TypeAdapter<Holding> {
  @override
  final int typeId = 2;

  @override
  Holding read(BinaryReader reader) => Holding(
        reader.readString(),
        reader.readDouble(),
        reader.readDouble(),
      );

  @override
  void write(BinaryWriter writer, Holding obj) {
    writer.writeString(obj.symbol);
    writer.writeDouble(obj.quantity);
    writer.writeDouble(obj.average);
  }
}

class TradeOrderAdapter extends TypeAdapter<TradeOrder> {
  @override
  final int typeId = 3;

  @override
  TradeOrder read(BinaryReader reader) => TradeOrder(
        reader.readString(),
        reader.readString(),
        reader.readInt(),
        reader.readDouble(),
        DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      );

  @override
  void write(BinaryWriter writer, TradeOrder obj) {
    writer.writeString(obj.symbol);
    writer.writeString(obj.side);
    writer.writeInt(obj.quantity);
    writer.writeDouble(obj.price);
    writer.writeInt(obj.time.millisecondsSinceEpoch);
  }
}
