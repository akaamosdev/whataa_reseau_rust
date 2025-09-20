  import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

  final oCcy = NumberFormat("#,###.##", "fr");

  Widget headerTable(
    String label, {
    int flex = 1,
    TextAlign align = TextAlign.right,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(
          border: Border.symmetric(vertical: BorderSide(color: Colors.white)),
        ),
        child: Text(
          label,
          textAlign: align,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
