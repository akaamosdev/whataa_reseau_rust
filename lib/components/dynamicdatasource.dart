import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DynamicTable extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const DynamicTable({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text("Aucune donnée disponible"));
    }

    List<String> columns = data.first.keys.toList();

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(Colors.blue[100]),
        decoration: BoxDecoration(color: Colors.white60),
        columns: columns.map((col) {
          return DataColumn(label: Expanded(child: Text(col)));
        }).toList(),
        rows: data.map((row) {
          return DataRow(
            cells: columns.map((col) {
              var value = row[col]?.toString() ?? "";
              if (double.tryParse(value) != null) {
                value = NumberFormat("#,###.##", "fr_FR").format(double.parse(value));
              }
              return DataCell(Text(value));
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
