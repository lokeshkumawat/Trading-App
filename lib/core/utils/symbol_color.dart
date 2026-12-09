import 'package:flutter/material.dart';

Color symbolColor(String symbol) => const [
  Color(0xFF126B59),
  Color(0xFF4169A1),
  Color(0xFFB47A22),
  Color(0xFF7855A5),
][symbol.hashCode.abs() % 4];
