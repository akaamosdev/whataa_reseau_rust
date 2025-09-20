import 'package:flutter/services.dart';

extension StringExtension on String {
    String toCapitalize() {
      return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
    }
}



class DecimalTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Allow digits, dot, and comma
    final regExp = RegExp(r'^[0-9.,]*$');
    
    if (regExp.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}
