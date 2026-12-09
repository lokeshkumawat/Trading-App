import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class TableHeader extends StatelessWidget {
  const TableHeader({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'STOCK',
            style: TextStyle(color: muted, fontSize: 9, letterSpacing: .8),
          ),
        ),
        Text(
          'LTP',
          style: TextStyle(color: muted, fontSize: 9, letterSpacing: .8),
        ),
        SizedBox(
          width: 77,
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'CHANGE',
              style: TextStyle(color: muted, fontSize: 9, letterSpacing: .8),
            ),
          ),
        ),
      ],
    ),
  );
}
