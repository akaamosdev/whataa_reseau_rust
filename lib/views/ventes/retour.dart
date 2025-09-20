import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/views/ventes/create.dart';
import 'package:whataa/views/ventes/exports/document.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RMVenteIndexPage extends StatefulWidget {
  const RMVenteIndexPage({super.key});

  @override
  State<RMVenteIndexPage> createState() => _RMVenteIndexPageState();
}

class _RMVenteIndexPageState extends State<RMVenteIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentClientByType(ofset, type: 23);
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
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Row(
              children: [
                Expanded(
                    flex: 3,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed("/ventes");
                              },
                              icon: Icon(Icons.arrow_back)),
                          const Text(
                            'Retours clients',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    onChanged: (value) async {
                      setState(() {
                        documents = documentClientSearch(value, type: 23);
                      });
                    },
                    style: TextStyle(height: 0.8),
                    decoration: InputDecoration(
                        labelText: "Chercher ici",
                        suffixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.15,
              child: SingleChildScrollView(
                scrollDirection: axisDirectionToAxis(AxisDirection.down),
                child: Center(
                    child: FutureBuilder(
                  future: documents,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("Error : ${snapshot.error}");
                    } else {
                      dataLenght = snapshot.data!.length;
                      return DataTable(
                          columnSpacing: 40,
                          columns: const [
                            DataColumn(label: Text('N° retour')),
                            DataColumn(label: Text('Date ')),
                            DataColumn(label: Text('Client')),
                            DataColumn(label: Text('Article')),
                            DataColumn(label: Text('TVA')),
                            DataColumn(label: Text('M.TTC')),
                            DataColumn(label: Text('Remise')),
                            DataColumn(label: Text('M.Net')),
                            DataColumn(label: Text('Action')),
                          ],
                          rows: snapshot.data!
                              .map((document) => DataRow(cells: [
                                    DataCell(
                                        Text('${document['document_num']}')),
                                    DataCell(
                                        Text('${document['document_date']}')),
                                    DataCell(Text('${document['client']}')),
                                    DataCell(
                                        Text('${document['nombre_article']}')),
                                    DataCell(Text(
                                        oCcy.format(document['montant_tva'] ?? 0))),
                                    DataCell(Text(
                                        oCcy.format(document['montant_ttc'] ?? 0))),
                                    DataCell(Text(
                                        oCcy.format(document['montant_remise'] ?? 0))),
                                    DataCell(Text(
                                        oCcy.format(document['montant_net'] ?? 0))),
                                    DataCell(Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.visibility,
                                            color: Colors.black,
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).push(
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        PdfDocumentVentePage(
                                                          documentId:
                                                              document['id'],
                                                        )));
                                          },
                                        ),

                                        ///////
                                        document['doc_fils_id'] == null
                                            ? Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.edit,
                                                      color: Colors.black,
                                                    ),
                                                    onPressed: () {
                                                      Navigator.of(context).push(
                                                          MaterialPageRoute(
                                                              builder: (_) =>
                                                                  CreateVenteDocumentPage(
                                                                    typeDoc: 23,
                                                                    documentId:
                                                                        document[
                                                                            'id'],
                                                                    typeDocument:
                                                                        "Retour client",
                                                                  )));
                                                    },
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.delete,
                                                      color: Colors.red,
                                                    ),
                                                    onPressed: () {
                                                      confirmeDelete(context,document['id'],loadData);
                                                    },
                                                  ),
                                                ],
                                              )
                                            : SizedBox(),
                                      ],
                                    )),
                                  ]))
                              .toList());
                    }
                  },
                )),
              ),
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
                    icon: Icon(Icons.chevron_left),
                    label: Text('Prècédent')),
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
                    icon: Icon(Icons.chevron_right),
                    label: Text('Suivant'))
              ],
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => CreateVenteDocumentPage(
                    documentId: "",
                    typeDoc: 23,
                    typeDocument: "Retour client ",
                  )));
        },
        child: const Icon(Icons.add),
      ),
    );
  }}
