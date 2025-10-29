import 'package:whataa/components/constant_function.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

InputDecoration inpputDeco(String label, IconData icon) {
  return InputDecoration(
    hintText: label,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    fillColor: Colors.purple.withOpacity(0.1),
    filled: true,
    prefixIcon: Icon(icon),
  );
}


Widget akabtn(String label, BuildContext context, Function function) =>
    (SizedBox(
      height: MediaQuery.of(context).size.height / 20,
      width: double.infinity,
      child: ElevatedButton(
          style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(violet)),
          onPressed: () => function(),
          child: Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.white),
          )),
    ));
Widget akabtnColor(
        String label, Color color, BuildContext context, Function function) =>
    (SizedBox(
      height: MediaQuery.of(context).size.height / 20,
      width: double.infinity,
      child: ElevatedButton(
          style: ButtonStyle(
              elevation: WidgetStateProperty.all(8),
              backgroundColor: WidgetStateProperty.all<Color>(color)),
          onPressed: () => function(),
          child: Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.white),
          )),
    ));
InputDecoration inputDecoDrop(String label) {
  return InputDecoration(
    labelText: label,
    border: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.black87, width: 2)),
    /* enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.green, width: 1.5),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.green, width: 1.5),
    ), */
  );
}

//
Widget textFieldDigital(TextEditingController controller, String name, int flex,
    {TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false}) {
  return Expanded(
    flex: flex,
    child: Container(
      padding: const EdgeInsets.all(2),
      child: TextFormField(
        style: const TextStyle(height: 1),
        controller: controller,
        keyboardType: type,
        readOnly: isDisabled,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) =>
            (value!.isEmpty && required) ? 'Ce champs est obligatore' : null,
        decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder()),
      ),
    ),
  );
}
