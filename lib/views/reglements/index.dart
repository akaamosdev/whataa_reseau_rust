import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/models/reglement_documents.dart';
import 'package:whataa/views/fournisseurs/mvt-compte.dart';
import 'package:whataa/views/reglements/create.dart';
import 'package:whataa/views/reglements/recu-pdf.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReglementIndexPage extends StatefulWidget {
  const ReglementIndexPage({super.key});

  @override
  State<ReglementIndexPage> createState() => _ReglementIndexPageState();
}

class _ReglementIndexPageState extends State<ReglementIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> reglements;
  int pageNumber = 1;
  int pageSize = 25, dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      reglements = reglementFournisseurAll(ofset);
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
                          icon: Icon(Icons.arrow_back),
                        ),
                        const Text(
                          'Liste des reglements',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Tooltip(
                          message: "Retrait ou Versement Fournisseur",
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MvtFournisseurPage(),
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
                        reglements = reglementFournisseurSearch(value);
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
                            DataColumn(label: Text('Fournisseur')),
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
                                          Text('${reglement['fournisseur']}'),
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
                                                          ) => GenerateRecuPdfPage(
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
                                                                  ) => ReglementCreatePage(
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
                                                            context,
                                                            'reglements',
                                                            reglement['id'],
                                                            loadData,
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  )
                                                  : const SizedBox(),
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
              builder: (_) => ReglementCreatePage(reglementId: ""),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  //
  Future<void> confirmeDelete(
    BuildContext context,
    String table,
    String id,
    Function loadData,
  ) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Alert"),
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
                tableDelete(table, id);
                await regleDocDelete(id);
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
