import 'dart:io';

import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/views/stocks/create.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/article_controller.dart';
import '../../controllers/ligne_document.dart';
import '../../models/document.dart';
import '../../models/ligne_documents.dart';

class InventaireIndexPage extends StatefulWidget {
  const InventaireIndexPage({super.key});

  @override
  State<InventaireIndexPage> createState() => _InventaireIndexPageState();
}

class _InventaireIndexPageState extends State<InventaireIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  bool loading = false;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = documentInventaire(ofset);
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
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Padding(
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
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pushNamed("/dashboard");
                                    },
                                    icon: const Icon(Icons.arrow_back),
                                    tooltip: "Retour",
                                  ),
                                  const Text(
                                    'Inventaire de stocks',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            )),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            onChanged: (value) async {
                              setState(() {
                                documents = documentStockBySearch(
                                    type: 33, search: value);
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
                        scrollDirection:
                            axisDirectionToAxis(AxisDirection.down),
                        child: Center(
                            child: FutureBuilder(
                          future: documents,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator();
                            } else if (snapshot.hasError) {
                              return Text("Error : ${snapshot.error}");
                            } else {
                              return DataTable(
                                  //columnSpacing: 20,
                                  columns: const [
                                    DataColumn(label: Text('N° MVT')),
                                    DataColumn(label: Text('Date')),
                                    DataColumn(label: Text('stock théorique')),
                                    DataColumn(label: Text('Stock Inventaire')),
                                    DataColumn(label: Text('Action')),
                                  ],
                                  rows: snapshot.data!
                                      .map((document) => DataRow(cells: [
                                            DataCell(Text(
                                                '${document['document_num']}')),
                                            DataCell(Text(
                                                DateFormat('dd/MM/yyyy').format(DateTime.parse(document['document_date'])))),
                                            DataCell(Text(
                                                oCcy.format(document['stock'] ?? 0))),
                                            DataCell(Text(oCcy.format(
                                                document['inventaire'] ?? 0))),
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
                                                    generateExcel(
                                                        document['id']);
                                                  },
                                                ),
                                                document['doc_fils_id'] == null
                                                    ? IconButton(
                                                        icon: const Icon(
                                                          Icons
                                                              .check_circle_outline,
                                                          color: Colors.green,
                                                        ),
                                                        onPressed: () {
                                                          confirmeApplique(
                                                              context,
                                                              document);
                                                        },
                                                      )
                                                    : const SizedBox(),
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
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            //getFileUpload(context);
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => CreateStockPage(
                    documentId: "",
                    typeDoc: 33,
                    typeDocument: "Inventaire de stock")));
          },
          label: const Row(
            children: [
              Icon(Icons.add)
              //const Icon(Icons.upload_file),
              //Text('Importer')
            ],
          )),
    );
  }

//
  void appliqueInventory(Map<String, dynamic> document) async {
    var doc = Document(
        user_id: await getUserId(),
        id: const Uuid().v4(),
        document_num: await documentNum('MVE'),
        type_doc: 31,
        nombre_article: 1,
        fournisseur_id: "",
        client_id: "",
        doc_parent_id: document['id'],
        document_date: await getDateNow(),
        depot_id: document['depot_id'],
        boutique_id: await getBoutiqueId(),
        synchronise: 0);
    await documentInsert(doc);
    var lignes = await ligneByDocumentId(documentId: document['id']);
    for (var lig in lignes) {
      var ligneD = LigneDocument(
          document_id: doc.id!,
          id: const Uuid().v4(),
          article_id: lig['artId'],
          qte: double.parse(lig['qte'].toString()),
          qte_mvt_stock: double.parse(lig['qte'].toString()),
          qte_last_stock: 0,
          prix_achat_ttc: 0,
          prix_vente_ttc: 0,
          synchronise: 0);
      await ligneDocumentInsert(ligneD);
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inventaire appliqué avec succès')));
    loadData();
    setState(() {
      loading = false;
    });
  }

  //reintialise
  void reintialiseStock(Map<String, dynamic> document) async {
    setState(() {
      loading = true;
    });
    var doc = Document(
        user_id: await getUserId(),
        id: const Uuid().v4(),
        document_num: await documentNum('MVR'),
        type_doc: 30,
        nombre_article: 1,
        fournisseur_id: "",
        client_id: "",
        doc_parent_id: document['id'],
        document_date: await getDateNow(),
        depot_id: document['depot_id'],
        boutique_id: await getBoutiqueId(),
        synchronise: 0);
    await documentInsert(doc);
    // var arts = await articleAllId(); pour reinitialise all article stock
    var artIds = await articleDocIds(document['id']);
    var arts = await articleOnlyResetStockId(artIds);
    for (var artI in arts) {
      var ligneD = LigneDocument(
          document_id: doc.id!,
          id: const Uuid().v4(),
          article_id: artI['artId'],
          qte: artI['stock'],
          qte_mvt_stock: -1 * double.parse(artI['stock'].toString()),
          qte_last_stock: 0,
          prix_achat_ttc: 0,
          prix_vente_ttc: 0,
          synchronise: 0);
      await ligneDocumentInsert(ligneD);
    }
    appliqueInventory(document);
    await documentConfirme(document['id']);
  }

  void getFileUpload(BuildContext context) async {
    FilePickerResult? pickedFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      allowMultiple: false,
    );

    List<String> articleNoExists = [];
    if (pickedFile != null) {
      setState(() {
        loading = true;
      });

      var path = pickedFile.files.first.path!;
      final input = File(path).readAsBytesSync();
      var excel = Excel.decodeBytes(input);
      for (var table in excel.tables.keys) {
        var doc = Document(
            user_id: await getUserId(),
            id: const Uuid().v4(),
            document_num: await documentNum('MVI'),
            type_doc: 33,
            nombre_article: 1,
            fournisseur_id: "",
            client_id: "",
            document_date: await getDateNow(),
            depot_id: "1",
            boutique_id: await getBoutiqueId(),
            synchronise: 0);
        await documentInsert(doc);
        for (var row in excel.tables[table]!.rows) {
          List<String> parts = row[0]!.value.toString().split(',');
          var art = await getarticleOnlyByCodeBar(parts[0]);
          if (art.isNotEmpty) {
            storeInventorStock(
                doc.id!, art['articleId'], double.parse(parts[1]));
          } else {
            articleNoExists.add('${parts[0]},${parts[1]}');
          }
        }
        var lent = await articleIdInventoryNoExists(doc.id!);
        if (lent.isNotEmpty) {
          for (var articleId in lent) {
            storeInventorStock(doc.id!, articleId, 0);
          }
        }
      }

      if (articleNoExists.isNotEmpty) {
        _showForm(context, articleNoExists);
      }
    }
    loadData();
    setState(() {
      loading = false;
    });

    try {} catch (e) {}
  }

  Future<void> _showForm(BuildContext context, List artNoExists) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Article no exists'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 10,
            child: Column(
              children: [
                ...List.generate(artNoExists.length, (index) {
                  return ListTile(title: Text(artNoExists[index]));
                })
              ],
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              icon: const Icon(Icons.close),
              label: const Text('Fermer'),
            )
          ],
        );
      },
      barrierDismissible: false,
    );
  }

  //
  Future<void> confirmeApplique(
      BuildContext context, Map<String, dynamic> documentId) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Mise à jour stock'),
          content: const SizedBox(
            child: Text('Voullez vous vraiment mettre à jour votre stock '),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              icon: const Icon(Icons.close),
              label: const Text('Fermer'),
            ),
            ElevatedButton.icon(
              style: const ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(Colors.green)),
              onPressed: () {
                reintialiseStock(documentId);
                Navigator.pop(context, 'Oui');
              },
              icon: const Icon(
                Icons.check,
                color: Colors.white,
              ),
              label: const Text(
                'Oui',
                style: TextStyle(color: Colors.white),
              ),
            )
          ],
        );
      },
      barrierDismissible: false,
    );
  }

  //generate
  void generateExcel(String docId) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    var arts = await documentInventaireById(docId);
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];

    // Add some data to the sheet

    sheetObject.appendRow( [
      TextCellValue("Code barre"),
      TextCellValue("Désignation"),
      TextCellValue("Prix achat"),
      TextCellValue("Prix Vente"),
      TextCellValue("Stock théorique"),
      TextCellValue("Stock inventaire"),
      TextCellValue("Ecart"),
    ]);
    List.generate(
        arts.length,
        (index) => sheetObject.appendRow([
              TextCellValue(arts[index]['codeBar']),
              TextCellValue(arts[index]['designation'].toString()),
              TextCellValue(arts[index]['buy'].toString()),
              TextCellValue(arts[index]['seller'].toString()),
              TextCellValue(arts[index]['stock'].toString()),
              TextCellValue(arts[index]['inventaire'].toString()),
              TextCellValue(arts[index]['ecart'].toString()),
            ]));

    // Save the Excel file
    writeFileExcel(excel,
        "invenatire-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx");
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document enregistré avec succès')));
  }
}
