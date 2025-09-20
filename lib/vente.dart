import 'package:flutter/material.dart';

class VentePage extends StatefulWidget {
  const VentePage({super.key});

  @override
  State<VentePage> createState() => _VentePageState();
}

class _VentePageState extends State<VentePage> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Liste des articles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height -110,
            child: SingleChildScrollView(
              child: DataTable(columns: [
                DataColumn(label: Text('N° Facture')),
                DataColumn(label: Text('Date ')),
                DataColumn(label: Text('Client')),
                DataColumn(label: Text('Nb Article')),
                DataColumn(label: Text('Montant')),
                DataColumn(label: Text('Action')),
              ], rows: List.generate(50, (index) => DataRow(cells: [
                  DataCell(Text('300923150623')),
                  DataCell(Text('30/09/2023')),
                  DataCell(Text('CLIENT COMPTOIR')),
                  DataCell(Text("${index+3}")),
                  DataCell(Text('18 500,0')),
                  DataCell(IconButton(icon: Icon(Icons.delete,color: Colors.red,),onPressed: (){},)),
                ]), ),
              
              
              ),
            ),
          )
        ],
      ),
    );
  }
}