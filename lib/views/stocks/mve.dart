import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/views/stocks/index.dart';
import 'package:whataa/views/ventes/exports/document.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../models/document.dart';
import 'create.dart';
import 'exports/document.dart';

class MVEntreeIndexPage extends StatefulWidget {
  final int type;
  const MVEntreeIndexPage({super.key, required this.type});

  @override
  State<MVEntreeIndexPage> createState() => _MVEntreeIndexPageState();
}

class _MVEntreeIndexPageState extends State<MVEntreeIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentStockByType(ofset, type: widget.type);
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Row(
              children: [
                Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => const StockIndexPage()));
                              },
                              icon: const Icon(Icons.arrow_back)),
                          Text(
                            widget.type == 31
                                ? 'Les entrées en stocks'
                                : 'Les sorties de stocks',
                            style: const TextStyle(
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
                        documents = documentClientSearch(value, type: 21);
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
                      return const CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("Error : ${snapshot.error}");
                    } else {
                      return DataTable(
                          //columnSpacing: 20,
                          columns: const [
                            DataColumn(label: Text('N° MVT')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('qte stock')),
                            DataColumn(label: Text('M.TTC')),
                            DataColumn(label: Text('Action')),
                          ],
                          rows: snapshot.data!
                              .map((document) => DataRow(cells: [
                                    DataCell(
                                        Text('${document['document_num']}')),
                                    DataCell(
                                        Text('${document['document_date']}')),
                                    DataCell(Text('${document['qte_stock']}')),
                                    DataCell(Text(
                                        oCcy.format(document['montant_ttc'] ?? 0))),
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
                                                        PdfStockIndexPage(
                                                          documentId:
                                                              document['id'],
                                                        )));
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.black,
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).push(
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        CreateStockPage(
                                                          typeDoc: widget.type,
                                                          documentId:
                                                              document['id'],
                                                          typeDocument: "",
                                                        )));
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            confirmeDelete(context,
                                                document['id'], loadData);
                                          },
                                        ),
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
              builder: (_) => CreateStockPage(
                    documentId: "",
                    typeDoc: widget.type,
                    typeDocument: widget.type == 31
                        ? "Entrée de stock"
                        : "Sortie de stock",
                  )));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
