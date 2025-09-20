import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:whataa/services/decimal_digital.dart';

Widget textligne(
  String donne, {
  int flex = 1,
  TextAlign textAlign = TextAlign.right,
}) {
  return Expanded(
    flex: flex,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Text(
        donne,
        style: const TextStyle(fontWeight: FontWeight.bold),
        textAlign: textAlign,
      ),
    ),
  );
}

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

Widget textFieldD(
  TextEditingController controller,
  String name,
  int flex, {
  TextInputType type = TextInputType.name,
  bool required = true,
  bool isDisabled = false,
}) {
  return Expanded(
    flex: flex,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        style: const TextStyle(height: 1),
        controller: controller,
        keyboardType: type,
        readOnly: isDisabled,
        validator:
            (value) =>
                (value!.isEmpty && required)
                    ? 'Ce champs est obligatore'
                    : null,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}

Widget textFieldLigne(
  TextEditingController controller,
  String name,
  int flex,
  Function(String)? onSubmitted, {
  TextInputType type = TextInputType.name,
  bool required = true,
  bool isDisabled = false,
}) {
  return Expanded(
    flex: flex,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        onFieldSubmitted: onSubmitted,
        style: const TextStyle(height: 1),
        controller: controller,
        keyboardType: type,
        readOnly: isDisabled,
        validator:
            (value) =>
                (value!.isEmpty && required)
                    ? 'Ce champs est obligatore'
                    : null,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}

//
Widget textFieldQte(
  TextEditingController controller,
  String name,
  int flex,
  FocusNode qteFocus,
  Function(String)? onChanged,
  Function(String)? onFieldSubmitted, {
  TextInputType type = TextInputType.name,
  bool required = true,
  bool isDisabled = false,
}) {
  return Expanded(
    flex: flex,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        focusNode: qteFocus,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        keyboardType: TextInputType.number,
        inputFormatters: [DecimalInputFormatter()],
        style: const TextStyle(height: 1),
        controller: controller,
        readOnly: isDisabled,
        validator:
            (value) =>
                (value!.isEmpty && required)
                    ? 'Ce champs est obligatore'
                    : null,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}

Widget textFieldRemise(
  TextEditingController controller,
  String name,
  Function function,
  Function onChanged
) {
  return Expanded(
    flex: 1,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        onChanged: (value) {
          onChanged;
        },
        onFieldSubmitted: (value) {},
        style: const TextStyle(height: 1),
        readOnly: true,
        controller: controller,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}

// test montant
Widget textFieldNet(TextEditingController controller, String name) {
  return Expanded(
    flex: 1,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        style: const TextStyle(
          height: 1,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}

Widget textFieldPrice(
  TextEditingController controller,
  String name,
  Function function,
  Function onChanged
) {
  return Expanded(
    flex: 1,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        onChanged: (value) {
          onChanged;
        },
        onFieldSubmitted: (value) {
          function(value);
        },
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(height: 1),
        readOnly: true,
        controller: controller,
        decoration: InputDecoration(
          hintText: '',
          label: Text(name),
          border: const OutlineInputBorder(),
        ),
      ),
    ),
  );
}
