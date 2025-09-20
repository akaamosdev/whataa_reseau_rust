import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/models/reglement_documents.dart';
import 'package:whataa/views/ventes/reglements/create.dart';
import 'package:whataa/views/ventes/reglements/recu-pdf.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../clients/mvt-client.dart';

class ReglementClientIndex extends StatefulWidget {
  const ReglementClientIndex({super.key});

  @override
  State<ReglementClientIndex> createState() => _ReglementClientIndexState();
}

class _ReglementClientIndexState extends State<ReglementClientIndex> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> reglements;
  int pageNumber = 1;
  int pageSize = 25, dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      reglements = reglementClientll(ofset);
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
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed("/ventes");
                          },
                          icon: Icon(Icons.arrow_back),
                        ),
                        const Text(
                          'Reglements clients',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Tooltip(
                          message: "Retrait ou Versement client",
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MvtClientIndex(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.money,
                              semanticLabel: "Retrait ou Versement client",
                            ),
                            label: const Text('Retrait/versement'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    onChanged: (value) async {
                      setState(() {
                        reglements = reglementClientSearch(value);
                      });
                    },
                    style: TextStyle(height: 0.8),
                    decoration: InputDecoration(
                      labelText: "Chercher ici",
                      suffixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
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
                    future: reglements,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return Text("Error : ${snapshot.error}");
                      } else {
                        dataLenght = snapshot.data!.length;
                        return DataTable(
                          columnSpacing: 50,
                          columns: const [
                            DataColumn(label: Text('Numéro')),
                            DataColumn(label: Text('Date ')),
                            DataColumn(label: Text('Facture')),
                            DataColumn(label: Text('Client')),
                            DataColumn(label: Text('Caisse')),
                            DataColumn(label: Text('Paiement')),
                            DataColumn(label: Text('Montant')),
                            DataColumn(label: Text('Action')),
                          ],
                          rows:
                              snapshot.data!
                                  .map(
                                    (reglement) => DataRow(
                                      cells: [
                                        DataCell(
                                          Text('${reglement['reglement_num']}'),
                                        ),
                                        DataCell(
                                          Text(
                                            '${reglement['reglement_date']}',
                                          ),
                                        ),
                                        DataCell(
                                          Text('${reglement['document_num']}'),
                                        ),
                                        DataCell(
                                          Text('${reglement['client']}'),
                                        ),
                                        DataCell(
                                          Text('${reglement['caisse']}'),
                                        ),
                                        DataCell(
                                          Text('${reglement['modePay'] ?? ""}'),
                                        ),
                                        DataCell(
                                          Text(
                                            oCcy.format(
                                              reglement['montant'] ?? 0,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.visibility,
                                                  color: Colors.black,
                                                ),
                                                onPressed: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (
                                                            _,
                                                          ) => RecuClientPdfPage(
                                                            reglementId:
                                                                reglement['id'],
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                              reglement['comptabilise'] == null
                                                  ? Row(
                                                    children: [
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.edit,
                                                          color: Colors.black,
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(
                                                            context,
                                                          ).push(
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    _,
                                                                  ) => ReglementClientPage(
                                                                    reglementId:
                                                                        reglement['id'],
                                                                  ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.delete,
                                                          color: Colors.red,
                                                        ),
                                                        onPressed: () {
                                                          confirmeDelete(
                                                            reglement['id'],
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  )
                                                  : SizedBox(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                        );
                      }
                    },
                  ),
                ),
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
                          : Colors.white,
                    ),
                  ),
                  onPressed: () {
                    if (pageNumber > 1) {
                      pageNumber--;
                      loadData();
                    }
                  },
                  icon: Icon(Icons.chevron_left),
                  label: Text('Prècédent'),
                ),
                ElevatedButton.icon(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                      dataLenght == pageSize
                          ? Colors.deepOrange.shade200
                          : Colors.white,
                    ),
                  ),
                  onPressed: () async {
                    if (dataLenght == pageSize) {
                      pageNumber++;
                      loadData();
                    }
                  },
                  icon: Icon(Icons.chevron_right),
                  label: Text('Suivant'),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ReglementClientPage(reglementId: ""),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Future<void> confirmeDelete(String id) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Alert"),
          content: Text("Voulez vous supprimer cet élément"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Non');
              },
              child: const Text('Non'),
            ),
            TextButton(
              onPressed: () async {
                tableDelete("reglements", id);
                await regleDocDelete(id);
                Navigator.pop(context, 'Oui');
                loadData();
              },
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );
  }

  //
  Future<void> approuveDoc(String id) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Alert"),
          content: Text("Vous êtes sûr de vouloir confirmer la facture"),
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
      },
    );
  }
}
