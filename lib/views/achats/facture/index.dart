import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ecritureComptable.dart';
import 'package:whataa/views/achats/bc/create.dart';
import 'package:whataa/views/achats/exports/bc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FAFournisseurIndexPage extends StatefulWidget {
  const FAFournisseurIndexPage({super.key});

  @override
  State<FAFournisseurIndexPage> createState() => _FAFournisseurIndexPageState();
}

class _FAFournisseurIndexPageState extends State<FAFournisseurIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25, dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentAll(ofset, type: 1);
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
                                Navigator.of(context).pushNamed("/achats");
                              },
                              icon: const Icon(Icons.arrow_back)),
                          const Text(
                            'Liste des factures',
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
                        documents = documentSearch(value, type: 1);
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
                      return Text("error : ${snapshot.error}");
                    } else {
                      dataLenght = snapshot.data!.length;
                      return DataTable(
                        columnSpacing: 35,
                        columns: const [
                          DataColumn(label: Text('N° Facture')),
                          DataColumn(label: Text('Date ')),
                          DataColumn(label: Text('Fournisseur')),
                          DataColumn(label: Text('Article')),
                          DataColumn(label: Text('TVA')),
                          DataColumn(label: Text('M.TTC')),
                          DataColumn(label: Text('Remise')),
                          DataColumn(label: Text('M.Net')),
                          DataColumn(label: Text('Payé')),
                          DataColumn(label: Text('Reste')),
                          DataColumn(label: Text('Statut')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: snapshot.data!.map((document) {
                          return DataRow(cells: [
                            DataCell(Text('${document['document_num']}')),
                            DataCell(Text('${document['document_date']}')),
                            DataCell(Text('${document['fournisseur']}')),
                            DataCell(Text('${document['nombre_article']}')),
                            DataCell(Text(
                                oCcy.format(document['montant_tva'] ?? 0))),
                            DataCell(Text(
                                oCcy.format(document['montant_ttc'] ?? 0))),
                            DataCell(Text(
                                oCcy.format(document['montant_remise'] ?? 0))),
                            DataCell(Text(
                                oCcy.format(document['montant_net'] ?? 0))),
                            DataCell(
                                Text(oCcy.format(document['paye'] ?? 0))),
                            DataCell(
                                Text(oCcy.format(document['reste'] ?? 0))),
                            DataCell(document['reste'] == 0
                                ? const Text(
                                    "Soldé",
                                    style: TextStyle(color: Colors.green),
                                  )
                                : const Text(
                                    "Non Soldé",
                                    style: TextStyle(color: Colors.red),
                                  )),
                            DataCell(Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.visibility,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context)
                                        .push(MaterialPageRoute(
                                            builder: (_) => GeneratePdfPage(
                                                  documentId: document['id'],
                                                )));
                                  },
                                ),

                                ///////
                                document['reste'] != 0 &&
                                        document['comptabilise'] == null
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
                                                          BCFournisseurCreatePage(
                                                            typeDoc: 1,
                                                            documentId:
                                                                document['id'],
                                                            typeDocument:
                                                                "Facture fournisseur",
                                                          )));
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            onPressed: () {
                                              if (document['paye'] == 0 || document['paye'] == null) {
                                                confirmeDelete(context,
                                                    document['id'], loadData);
                                              } else {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(const SnackBar(
                                                        content: Text(
                                                            'Désolé vous ne pouvez pas supprimer cette facture')));
                                              }
                                            },
                                          ),
                                        ],
                                      )
                                    : const SizedBox(),
                              ],
                            )),
                          ]);
                        }).toList(),
                      );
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
              builder: (_) => BCFournisseurCreatePage(
                    documentId: "",
                    typeDoc: 1,
                    typeDocument: "Facture fournisseur ",
                  )));
        },
        child: const Icon(Icons.add),
      ),
    );
  }


  //
  Future<void> approuveDoc(String id) async {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Alert"),
            content:
                const Text("Vous êtes sûr de vouloir confirmer la facture"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, 'Fermer');
                },
                child: const Text('Non'),
              ),
              TextButton(
                onPressed: () async {
                  await documentConfirme(id);
                  loadData();

                  Navigator.pop(context, 'Oui');
                },
                child: const Text('Oui'),
              ),
            ],
          );
        });
  }
}
