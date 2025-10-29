import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';

import 'package:whataa/views/clients/create.dart';
import 'package:whataa/views/clients/details.dart';
import 'package:whataa/views/clients/imprimer.dart';
import 'package:whataa/views/clients/mvt-client.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ClientPage extends StatefulWidget {
  const ClientPage({super.key});

  @override
  State<ClientPage> createState() => _ClientPageState();
}

class _ClientPageState extends State<ClientPage> {
  late Future<List<Map<String, dynamic>>> clients;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  final oCcy = NumberFormat("#,###.##", "fr");
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      clients = clientPaginate(ofset, '');
    });
  }

  @override
  void initState() {
    loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            children: [
              IconButton(
                  tooltip: "Retour",
                  onPressed: () {
                    Navigator.of(context).pushNamed("/dashboard");
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                  )),
            ],
          ),
        ),
        title: Row(
          children: [
            const Text(
              'Liste des clients',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              width: 10,
            ),
            ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ImprimerClientPDF(articles: clients)));
                },
                icon: const Icon(Icons.print),
                label: const Text('Imprimer')),
            const SizedBox(
              width: 10,
            ),
            ElevatedButton.icon(
                onPressed: () {
                  generateExcel(clients);
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('Exporter')),
            const SizedBox(
              width: 10,
            ),
            Tooltip(
              message: "Retrait ou Versement client",
              child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MvtClientIndex()));
                  },
                  icon: const Icon(
                    Icons.money,
                    semanticLabel: "Retrait ou Versement client",
                  ),
                  label: const Text('Retrait/versement')),
            )
          ],
        ),
        actions: [
          SizedBox(
            width: 250,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextFormField(
                onChanged: (value) async {
                  setState(() {
                    clients = clientPaginate(0, value);
                  });
                },
                style: const TextStyle(height: 0.8),
                decoration: InputDecoration(
                    labelText: "Chercher ici",
                    suffixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15))),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.2,
              child: SingleChildScrollView(
                  child: FutureBuilder(
                future: clients,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text("Error : ${snapshot.error}");
                  } else {
                    dataLenght = snapshot.data!.length;
                    return DataTable(
                        columnSpacing: 50,
                        columns: const [
                          DataColumn(label: Text('Code')),
                          DataColumn(label: Text('Denomination ')),
                          DataColumn(label: Text('Mobile')),
                          DataColumn(label: Text('Adresse')),
                          DataColumn(label: Text('Email')),
                          DataColumn(label: Text('N° RC')),
                          DataColumn(label: Text('N° CC')),
                          DataColumn(label: Text('Solde')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: snapshot.data!.map((client) {
                          return DataRow(cells: [
                            DataCell(Text('${client['code']}')),
                            DataCell(Text('${client['denomination']}')),
                            DataCell(Text('${client['phone_mobil']}')),
                            DataCell(Text('${client['address_phy']}')),
                            DataCell(Text('${client['address_mail']}')),
                            DataCell(Text("${client['nb_commerce']}")),
                            DataCell(Text("${client['nb_contribuable']}")),
                            DataCell(Text(
                                "${client['solde'] != null ? oCcy.format(client['solde']) : 0}")),
                            DataCell(Row(
                              children: [
                                IconButton(onPressed: (){
                                  Navigator.of(context).push(MaterialPageRoute(builder: (builder)=>DetailCilentPage(clientId: client['id'])));
                                }, icon: Icon(Icons.visibility)),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) => ClientCreatePage(
                                                client: client)));
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    if (client['nb_document'] == null) {
                                      confirmeTable(context, "clients",
                                          client['id'], loadData);
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  "Désolé veuillez supprimer tous les documends ce client d'abord.")));
                                    }
                                  },
                                )
                              ],
                            )),
                          ]);
                        }).toList());
                  }
                },
              )),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            pageNumber > 1
                                ? Colors.deepOrange.shade200
                                : Colors.white)),
                    onPressed: () {
                      if (pageNumber > 1) {
                        pageNumber--;
                        loadData();
                      }
                    },
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Prècédent')),
                ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            dataLenght == pageSize
                                ? Colors.deepOrange.shade200
                                : Colors.white)),
                    onPressed: () async {
                      if (dataLenght == pageSize) {
                        pageNumber++;
                        loadData();
                      }
                    },
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Suivant'))
              ],
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const ClientCreatePage(
                    client: {},
                  )));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

void generateExcel(var art) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await art;

    // Add some data to the sheet

    sheetObject.appendRow( [
      TextCellValue("Code"),
      TextCellValue("Denomination"),
      TextCellValue("Mobile"),
      TextCellValue("Tél"),
      TextCellValue("Email"),
      TextCellValue("N°RC"),
      TextCellValue("N° CC"),
      TextCellValue("Solde"),
    ]);
    List.generate(
        arts.length,
        (index) => sheetObject.appendRow([
              TextCellValue(arts[index]['code']),
              TextCellValue(arts[index]['denomination'].toString()),
              TextCellValue(arts[index]['phone_mobil'].toString()),
              TextCellValue(arts[index]['phone_fix'].toString()),
              TextCellValue(arts[index]['address_mail'].toString()),
              TextCellValue(arts[index]['nb_commerce'].toString()),
              TextCellValue(arts[index]['nb_contribuable'].toString()),
              TextCellValue(arts[index]['solde'].toString()),
            ]));

    // Save the Excel file
    writeFileExcel(excel,
        "liste-client-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx");
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document enregistré avec succès')));
  }
}
