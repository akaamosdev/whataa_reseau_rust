import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/views/achats/bc/create.dart';
import 'package:whataa/views/achats/bc/generate_bc.dart';
import 'package:whataa/views/achats/exports/bc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class BCFournisseurIndexPage extends StatefulWidget {
  const BCFournisseurIndexPage({super.key});

  @override
  State<BCFournisseurIndexPage> createState() => _BCFournisseurIndexPageState();
}

class _BCFournisseurIndexPageState extends State<BCFournisseurIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentAll(ofset, type: 12);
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
                            Navigator.of(context).pushNamed("/achats");
                          },
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const Text(
                          'Bons de commande',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute(builder: (builder)=>BonGeneratePage()));
                          },
                          label: Text('Generé un BC'),
                          icon: Icon(Icons.download),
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
                        documents = documentSearch(value, type: 12);
                      });
                    },
                    style: const TextStyle(height: 0.8),
                    decoration: InputDecoration(
                      labelText: "Chercher ici",
                      suffixIcon: const Icon(Icons.search),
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
                    future: documents,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return Text('Error : ${snapshot.error}');
                      } else {
                        return DataTable(
                          columnSpacing: 20,
                          columns: const [
                            DataColumn(label: Text('N° Facture')),
                            DataColumn(label: Text('Date ')),
                            DataColumn(label: Text('Fournisseur')),
                            DataColumn(label: Text('Article')),
                            DataColumn(label: Text('TVA')),
                            DataColumn(label: Text('AIRSI')),
                            DataColumn(label: Text('M.TTC')),
                            DataColumn(label: Text('Remise')),
                            DataColumn(label: Text('M.Net')),
                            DataColumn(label: Text('Statut')),
                            DataColumn(label: Text('Action')),
                          ],
                          rows:
                              snapshot.data!.map((document) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text('${document['document_num']}'),
                                    ),
                                    DataCell(
                                      Text('${document['document_date']}'),
                                    ),
                                    DataCell(
                                      Text('${document['fournisseur']}'),
                                    ),
                                    DataCell(
                                      Text('${document['nombre_article']}'),
                                    ),
                                    DataCell(
                                      Text(
                                        oCcy.format(
                                          document['montant_tva'] ?? 0,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        oCcy.format(
                                          document['montant_airsi'] ?? 0,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        oCcy.format(
                                          document['montant_ttc'] ?? 0,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        oCcy.format(
                                          document['montant_remise'] ?? 0,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        oCcy.format(
                                          document['montant_net'] ?? 0,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      document['doc_fils_id'] != null
                                          ? const Text(
                                            "Approuvé",
                                            style: TextStyle(
                                              color: Colors.green,
                                            ),
                                          )
                                          : const Text(
                                            "Non Approuvé",
                                            style: TextStyle(color: Colors.red),
                                          ),
                                    ),
                                    DataCell(
                                      Row(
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
                                                  builder:
                                                      (_) => GeneratePdfPage(
                                                        documentId:
                                                            document['id'],
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                          document['doc_fils_id'] == null
                                              ? Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.check_box,
                                                      color: Colors.orange,
                                                    ),
                                                    onPressed: () {
                                                      approuveDoc(
                                                        document['id'],
                                                      );
                                                    },
                                                  ),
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
                                                              ) => BCFournisseurCreatePage(
                                                                typeDoc: 12,
                                                                documentId:
                                                                    document['id'],
                                                                typeDocument:
                                                                    "Bon de commande fournisseur",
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
                                                        document['id'],
                                                        loadData,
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
                                );
                              }).toList(),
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
              builder:
                  (_) => BCFournisseurCreatePage(
                    documentId: "",
                    typeDoc: 12,
                    typeDocument: "Bon de commande ",
                  ),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  //
  Future<void> approuveDoc(String id) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Alert"),
          content: Text("Vous êtes sûr de vouloir générer un Bon de livraison"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              child: const Text('Non'),
            ),
            TextButton(
              onPressed: () async {
                var doc = await documentById(documentId: id);
                var docNew = Document(
                  user_id: await getUserId(),
                  id: Uuid().v4(),
                  document_num: await numeroDocumentTable(13, 'BLF'),
                  type_doc: 13,
                  nombre_article: doc['nombre_article'],
                  montant_net: doc['montant_net'],
                  montant_ttc: doc['montant_ttc'],
                  montant_remise: doc['montant_remise'],
                  montant_airsi: doc['montant_airsi'],
                  montant_tva: doc['montant_tva'],
                  fournisseur_id: doc['fournisseur_id'],
                  doc_parent_id: id,
                  client_id: "",
                  document_date: doc['document_date'],
                  depot_id: doc['depot_id'],
                  boutique_id: await getBoutiqueId(),
                  synchronise: 0,
                );
                var docC = documentInsert(docNew);

                var lignes = await ligneDocumentById(documentId: id);
                for (var ligne in lignes) {
                  var ligstoe = LigneDocument(
                    id: Uuid().v4(),
                    document_id: docNew.id,
                    article_id: ligne.articleId,
                    prix_achat_ttc: ligne.priceBuy,
                    prix_vente_ttc: ligne.priceSeller,
                    qte: ligne.qty,
                    qte_mvt_stock: ligne.qty,
                    taux_remise: ligne.tauxRemise,
                    montant_ttc: ligne.priceBuy! * ligne.qty!,
                    montant_net: ligne.total,
                    montant_remise: ligne.montantRemise,
                    achever: 0,
                    synchronise: 0,
                  );
                  await ligneDocumentInsert(ligstoe);
                }
                await documentParent(id, docNew.id!);

                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => BCFournisseurIndexPage()),
                );
              },
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );
  }
}
