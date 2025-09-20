import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/views/achats/bc/create.dart';
import 'package:whataa/views/achats/exports/bc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class RetourFournisseurIndexPage extends StatefulWidget {
  const RetourFournisseurIndexPage({super.key});

  @override
  State<RetourFournisseurIndexPage> createState() => _RetourFournisseurIndexPageState();
}

class _RetourFournisseurIndexPageState extends State<RetourFournisseurIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25,dataLenght=0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentAll(ofset, type: 14);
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
                                Navigator.of(context).pushNamed("/achats");
                              },
                              icon: Icon(Icons.arrow_back)),
                          const Text(
                            'Retours fournisseurs',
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
                        documents = documentSearch(value,type: 14);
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
               height: MediaQuery.of(context).size.height / 1.2,
              child: SingleChildScrollView(
                scrollDirection: axisDirectionToAxis(AxisDirection.down),
                child: Center(
                  child: FutureBuilder(future: documents, builder:(context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    } else if(snapshot.hasError) {
                      return Text("Error : ${snapshot.error}");
                    }else{
                        dataLenght=snapshot.data!.length;
                      return DataTable(
                    columnSpacing:40,
                    columns: const [
                      DataColumn(label: Text('N° retour')),
                      DataColumn(label: Text('Date ')),
                      DataColumn(label: Text('Fournisseur')),
                      DataColumn(label: Text('Article')),
                      DataColumn(label: Text('TVA')),
                      DataColumn(label: Text('M.TTC')),
                      DataColumn(label: Text('Remise')),
                      DataColumn(label: Text('M.Net')),
                      DataColumn(label: Text('Action')),
                    ],
                    rows:snapshot.data!.map((document) {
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
                        
                        DataCell(Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.visibility,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => GeneratePdfPage(
                                          documentId: document['id'],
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
                                                      BCFournisseurCreatePage(
                                                        typeDoc: 14,
                                                        documentId:
                                                            document
                                                                ['id'],
                                                        typeDocument:
                                                            "Retour fournisseur",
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
                                  )
                                : SizedBox(),
                          ],
                        )),
                      ]);
                    }).toList(),
                  );
                    }
                  },)
                ),
              ),
            ),
             Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            pageNumber >1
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
              builder: (_) => BCFournisseurCreatePage(
                    documentId: "",
                    typeDoc: 14,
                    typeDocument: "Retour fournisseur ",
                  )));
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
            content:
                Text("Vous êtes sûr de vouloir générer un Bon de livraison"),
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
                      document_num: await numeroDocumentTable(1, 'FA'),
                      type_doc: 1,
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
                      boutique_id:  await  getBoutiqueId(),
                      synchronise: 0);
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
                      synchronise: 0
                    );
                    await ligneDocumentInsert(ligstoe);
                  }
                  await documentParent(id, docNew.id!);
                  loadData();

                  Navigator.of(context).push(MaterialPageRoute(builder: (_)=>RetourFournisseurIndexPage()));
                },
                child: const Text('Oui'),
              ),
            ],
          );
        });
  }
}
