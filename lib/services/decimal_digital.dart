import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DecimalInputFormatter extends TextInputFormatter {
  final int decimalRange;

  DecimalInputFormatter({this.decimalRange = 2});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final regex = RegExp(r'^\d*\.?\d{0,' + decimalRange.toString() + r'}$');
    
    if (regex.hasMatch(newValue.text) || newValue.text.isEmpty) {
      return newValue;
    }
    
    return oldValue;
  }
}
/*   final oCcy = NumberFormat("#,###.##", "fr"); */
  final boldText= FontWeight.bold;
