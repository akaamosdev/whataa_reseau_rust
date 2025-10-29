import 'package:whataa/components/constant_function.dart';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/services/decimal_digital.dart';
import 'package:whataa/views/stocks/inventaire.dart';
import 'package:whataa/views/stocks/widget_stock.dart';
import 'package:whataa/views/ventes/facture.dart';
import 'package:whataa/views/ventes/retour.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'mve.dart';

class CreateStockPage extends StatefulWidget {
  String documentId, typeDocument;
  int typeDoc;
  CreateStockPage({
    super.key,
    required this.documentId,
    required this.typeDocument,
    required this.typeDoc,
  });

  @override
  State<CreateStockPage> createState() => _CreateStockPageState();
}

class _CreateStockPageState extends State<CreateStockPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> formRegKey = GlobalKey<FormState>();
  TextEditingController denomination = TextEditingController();
  //ligne
  TextEditingController code = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController qte = TextEditingController();
  TextEditingController priceAchat = TextEditingController();
  TextEditingController priceVente = TextEditingController();
  TextEditingController remise = TextEditingController();
  TextEditingController montantNet = TextEditingController();
  TextEditingController numeroDocument = TextEditingController();
  TextEditingController typeDocument = TextEditingController();
  TextEditingController dateCreation = TextEditingController();

  //fournisseur
  TextEditingController nb_commerce = TextEditingController();
  TextEditingController phone_mobil = TextEditingController();
  TextEditingController addressEmail = TextEditingController();

  TextEditingController faxe = TextEditingController();

  String table = "clients",
      _date_english_creat = "",
      client_id = "",
      mode_paiement_id = "",
      caisse_id = "",
      depot_id = "";
  FocusNode qteFocus = FocusNode();
  List<LigneDocCu> lignes = [];
  int ligneIndex = -1;
  List<Map<String, dynamic>> clients = [
    {'id': '', 'denomination': 'Choisir'},
  ];
  int stTva = 0, stAirsi = 0;
  List<Map<String, dynamic>> modePaiments = [
    {'id': '', 'name': 'Choisir'},
  ];
  List<Map<String, dynamic>> caisses = [
    {'id': '', 'name': 'Choisir'},
  ];
  List<Map<String, dynamic>> depots = [
    {'id': '', 'name': 'Choisir'},
  ];
  double sumTotal = 0;
  double sumRemise = 0;
  double netPay = 0;
  double tauxremise = 0;
  double montantRemise = 0;
  double compTva = 0;
  double tauxAIRSI = 0;
  double montTva = 0;
  double montantAirsi = 0;
  double montantTTC = 0, stockArticleCurrent = 0, qteTotal = 0;
  int isStock = 1;

  final oCcy = NumberFormat("#,###.##", "fr");
  String articleID = "";
  bool editLigne = false;
  late List<Map<String, dynamic>> articleDefaults = [
    {'': 'Choisir'},
  ];
  List<Map<String, dynamic>> _articles = [];
  Map<String, dynamic> selectArticles = {};
  void loadData() async {
    String docType = "";
    switch (widget.typeDoc) {
      case 31:
        docType = "MVE";
        break;
      case 32:
        docType = "MVS";
        break;
      case 33:
        docType = "MVI";
      default:
    }
    getDateCreation(selectedDate);
    var art = await articleAll(" ", depot_id);
    var clien = await clientAll();
    var cod = await numeroDocumentTable(widget.typeDoc, docType);
    compTva = await getCompagnyTva();
    tauxAIRSI = await getCompagnyAirsi();
    var deps = await depotAllByDefaut();
    setState(() {
      numeroDocument.text = cod;
      clients.addAll(clien);
      _articles.addAll(art);
      typeDocument.text = widget.typeDocument;
      depot_id = deps.first['id'];
      depots = deps;
      if (compTva != 0) {
        stTva = 1;
      }
      if (tauxAIRSI != 0) {
        stAirsi = 1;
      }
    });
  }

  DateTime selectedDate = DateTime.now();
  Future<void> _selectDateCreat() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      //locale: const Locale('fr', 'FR'), // Set the locale to French
    );
    if (picked != null && picked != selectedDate) {
      getDateCreation(picked);
    }
  }

  void getDateCreation(DateTime picked) async {
    setState(() {
      selectedDate = picked;
      _date_english_creat =
          '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-'
          '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
      dateCreation.text =
          '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
    });
  }

  //
  void editForm() async {
    var doc = await documentStockById(documentId: widget.documentId);
    var art = await articleAll(" ", depot_id);
    var clien = await clientAll();
    var lign = await ligneDocumentById(documentId: widget.documentId);
    var deps = await depotAllByDefaut();

    getDateCreation(DateTime.parse(doc['document_date']));
    compTva = await getCompagnyTva();
    tauxAIRSI = await getCompagnyAirsi();

    setState(() {
      numeroDocument.text = doc['document_num'];
      clients.addAll(clien);
      _articles.addAll(art);
      typeDocument.text = widget.typeDocument;
      lignes = lign;
      qteTotal = doc['qte_stock'];
      netPay = doc['montant_net'];
      sumRemise = doc['montant_remise'];
      sumTotal = calTotaux();
      montTva = doc['montant_tva'];
      depot_id = doc['depot_id'];
      montantAirsi = doc['montant_airsi'];
      montantTTC = doc['montant_ttc'];
      depots = deps;
      stTva = (compTva != 0 && doc["montant_tva"] != 0) ? 1 : 0;
      stAirsi = (tauxAIRSI != 0 && doc['montant_airsi'] != 0) ? 1 : 0;
    });
  }

  void searchArticle(String value) async {
    var art = await articleSearch(value, depot_id);
    if (art.length == 1) {
      setState(() {
        articleID = art[0]['id'];
        code.text = art[0]['code'];
        name.text = art[0]['name'];
        qte.text = '1';
        remise.text = "0";
        priceAchat.text = art[0]['price_buy'].toString();
        priceVente.text = art[0]['price_seller'].toString();
        calMont();
      });
      FocusScope.of(context).requestFocus(qteFocus);
    } else {
      setState(() {
        _articles = art;
      });
    }
  }

  void articleFound(var art) async {
    setState(() {
      articleID = art['id'];
      code.text = art['code'];
      name.text = art['name'];
      qte.text = '1';
      remise.text = "0";
      priceAchat.text = art['price_buy'].toString();
      priceVente.text = art['price_seller'].toString();
      stockArticleCurrent = double.parse(art['stock'].toString());
      isStock = int.parse(art['is_stock'].toString());
      calMont();
    });
    FocusScope.of(context).requestFocus(qteFocus);
  }

  @override
  void initState() {
    if (widget.documentId.isEmpty) {
      loadData();
    } else {
      editForm();
    }
    super.initState();
  }

  void storeDocument() async {
    var doc = Document(
      user_id: await getUserId(),
      id: widget.documentId.isNotEmpty ? widget.documentId : const Uuid().v4(),
      document_num: numeroDocument.text,
      type_doc: widget.typeDoc,
      nombre_article: lignes.length.toDouble(),
      montant_net: netPay,
      montant_ttc: sumTotal,
      montant_remise: sumRemise,
      montant_airsi: montantAirsi,
      montant_tva: montTva,
      fournisseur_id: "",
      client_id: "",
      document_date: _date_english_creat,
      depot_id: depot_id,
      boutique_id: await getBoutiqueId(),
      synchronise: 0,
    );

    if (widget.documentId.isEmpty) {
      await documentInsert(doc);
    } else {
      await documentUpdate(doc);
    }
    double qteMvtStock = 0;
    // Object lasStock=widget.typeDoc == 33 ? await articleStockId(ligne.articleId!) : 0;

    List<LigneDocument> ligs =
        lignes.map((ligne) {
          if (widget.typeDoc == 32) {
            qteMvtStock = -1 * ligne.qty!;
          } else if (widget.typeDoc == 31) {
            qteMvtStock = ligne.qty!;
          }

          var ligstoe = LigneDocument(
            id: const Uuid().v4(),
            document_id: doc.id,
            article_id: ligne.articleId,
            prix_achat_ttc: ligne.priceBuy,
            prix_vente_ttc: ligne.priceSeller,
            qte: ligne.qty,
            qte_mvt_stock: qteMvtStock,
            taux_remise: tauxremise,
            montant_ttc: ligne.priceSeller! * ligne.qty!,
            montant_net: ligne.total,
            montant_remise: ligne.montantRemise,
            achever: 1,
            synchronise: 0,
            qte_last_stock: 0,
          );
          return ligstoe;
        }).toList();

    if (widget.documentId != "") {
      await resetLigneDocuments(documentId: widget.documentId);
    }
 //   await saveDocumentWithLignes(doc, ligs);

    switch (widget.typeDoc) {
      case 31:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MVEntreeIndexPage(type: 31)),
        );
        break;
      case 32:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MVEntreeIndexPage(type: 32)),
        );
        break;
      case 33:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const InventaireIndexPage()));
        break;
      default:
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Document crée avec succès")));
  }

  void showAlertCustomer() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                color: Colors.white,
                height: MediaQuery.of(context).size.height / 1.5,
                width: MediaQuery.of(context).size.width / 1.5,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        onChanged: (value) async {
                          var art = await articleSearch(value, depot_id);
                          if (art.length == 1) {
                            articleFound(art[0]);
                          }
                          setState(() {
                            _articles = art;
                          });
                        },
                        decoration: const InputDecoration(
                          label: Text('Rechercher......'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const Divider(),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Code',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Code barre',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              'Article',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Prix achat',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Prix vente',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Stock',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: List.generate(
                          _articles.length,
                          (index) => MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onDoubleTap: () async {
                                articleFound(_articles[index]);
                                Navigator.of(context).pop(context);
                              },
                              onTap: () {
                                setState(() {
                                  articleID = _articles[index]['id'];
                                  selectArticles = _articles[index];
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      articleID == _articles[index]['id']
                                          ? Colors.pinkAccent.withOpacity(.5)
                                          : Colors.white,
                                  border: Border.all(color: Colors.black12),
                                ),
                                padding: const EdgeInsets.all(5),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        '${_articles[index]['code'] ?? ""}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        '${_articles[index]['code_bar'] ?? ""}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        '${_articles[index]['name'] ?? ""}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        '${_articles[index]['price_buy'] ?? ""}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        '${_articles[index]['price_seller'] ?? ""}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        '${_articles[index]['stock'] ?? ""}',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () {
                articleFound(selectArticles);
                Navigator.of(context).pop(context);
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg-naturel-03.jpg"),
            fit: BoxFit.cover,
            opacity: 1,
          ),
        ),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width / 1.1,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: TextFormField(
                                    style: const TextStyle(height: 1),
                                    validator:
                                        (value) =>
                                            (value! == '')
                                                ? 'Champ obligatoire '
                                                : null,
                                    decoration: InputDecoration(
                                      labelText: 'Date',
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.calendar_today),
                                        onPressed: () {
                                          _selectDateCreat();
                                        },
                                      ),
                                      border: const OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                    readOnly: true,
                                    controller: dateCreation,
                                  ),
                                ),
                              ),
                              textField(
                                numeroDocument,
                                'Numéro de document',
                                1,
                              ),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  decoration: const InputDecoration(
                                    label: Text("DEPÔT DE STOCKAGE"),
                                    border: OutlineInputBorder(),
                                  ),
                                  value: depot_id,
                                  onChanged: (String? newValue) async {
                                    if (newValue!.isNotEmpty) {}
                                    setState(() {
                                      depot_id = newValue;
                                    });
                                  },
                                  validator:
                                      (value) =>
                                          (value == "")
                                              ? 'Champ obligatoire '
                                              : null,
                                  items:
                                      depots
                                          .map<DropdownMenuItem<String>>(
                                            (Map<String, dynamic> item) =>
                                                DropdownMenuItem<String>(
                                                  value: item['id'].toString(),
                                                  child: Text(
                                                    '${item['name']}',
                                                  ),
                                                ),
                                          )
                                          .toList(),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              textFieldLigne(code, 'Code barre', 1, (value) {
                                searchArticle(value);
                              }, required: false),
                              textFieldLigne(name, 'Designation', 3, (value) {
                                searchArticle(value);
                              }, required: false),
                              textFieldQte(
                                qte,
                                'Quantité',
                                1,
                                qteFocus,
                                (value) {
                                  if (value.isNotEmpty) {
                                    calMont();
                                  }
                                },
                                (value) {
                                  if (double.parse(qte.text) > 0 &&
                                      articleID != "") {
                                    addLigne();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Veuillez choisir un article",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                required: false,
                              ),
                              textFieldPrice(
                                priceAchat,
                                'Prix achat',
                                () {
                                  if (double.parse(qte.text) > 0 &&
                                      articleID != "") {
                                    addLigne();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Veuillez choisir un article",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                (value) {
                                  if (value.isNotEmpty) {
                                    calMont();
                                  }
                                },
                              ),
                              textFieldPrice(
                                priceVente,
                                'Prix vente',
                                () {
                                  if (double.parse(qte.text) > 0 &&
                                      articleID != "") {
                                    addLigne();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Veuillez choisir un article",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                (value) {
                                  if (value.isNotEmpty) {
                                    calMont();
                                  }
                                },
                              ),
                              textFieldRemise(
                                remise,
                                'Remise',
                                () {
                                  if (double.parse(qte.text) > 0 &&
                                      articleID != "") {
                                    addLigne();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Veuillez choisir un article",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                (value) {
                                  if (value.isNotEmpty) {
                                    calMont();
                                  }
                                },
                              ),
                              textFieldNet(montantNet, 'Montant'),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () async {
                                  showAlertCustomer();
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Nouveau'),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  deleteLigne();
                                  resetForm();
                                },
                                icon: const Icon(Icons.delete),
                                label: const Text('Supprimer'),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  if (double.parse(qte.text) > 0 &&
                                      articleID != "") {
                                    addLigne();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Veuillez choisir un article",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.save),
                                label: const Text('Enregistrer'),
                              ),
                            ],
                          ),
                          const Divider(),
                          Container(
                            child: Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Row(
                                    children: [
                                      headerTable(
                                        'Code barre',
                                        align: TextAlign.left,
                                      ),
                                      headerTable(
                                        'Désignation',
                                        flex: 3,
                                        align: TextAlign.left,
                                      ),
                                      headerTable('Quantité'),
                                      headerTable('Prix achat'),
                                      headerTable('Prix vente'),
                                      headerTable('Remise'),
                                      headerTable('Montant'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height / 1.6,
                            child: SingleChildScrollView(
                              child: Column(
                                children: List.generate(
                                  lignes.length,
                                  (index) => lignepanier(lignes[index], index),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Form(
                      key: formRegKey,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(flex: 2, child: SizedBox()),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              padding: const EdgeInsets.only(
                                                left: 5,
                                              ),
                                              child: const Text(
                                                'Quantité Total: ',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                              ),
                                              child: Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.all(
                                                  5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.greenAccent,
                                                  borderRadius:
                                                      BorderRadius.circular(7),
                                                ),
                                                child: Text(
                                                  oCcy.format(qteTotal),
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      ////
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            ElevatedButton.icon(
                                              onPressed: () {
                                                switch (widget.typeDoc) {
                                                  case 31:
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder:
                                                            (_) =>
                                                                const MVEntreeIndexPage(
                                                                  type: 31,
                                                                ),
                                                      ),
                                                    );
                                                    break;
                                                  case 32:
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder:
                                                            (_) =>
                                                                const MVEntreeIndexPage(
                                                                  type: 32,
                                                                ),
                                                      ),
                                                    );
                                                    break;
                                                  case 33:
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder:
                                                            (_) =>
                                                                const InventaireIndexPage(),
                                                      ),
                                                    );
                                                    break;
                                                  default:
                                                }
                                              },
                                              icon: const Icon(Icons.close),
                                              label: const Text('Fermer'),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              child: ElevatedButton.icon(
                                                style: ButtonStyle(
                                                  backgroundColor:
                                                      WidgetStateProperty.all(
                                                        Colors.green,
                                                      ),
                                                ),
                                                onPressed: () {
                                                  if (formKey.currentState!
                                                      .validate()) {
                                                    storeDocument();
                                                  }
                                                },
                                                icon: const Icon(
                                                  Icons.check,
                                                  color: Colors.white,
                                                ),
                                                label: const Text(
                                                  'Valider',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /////////////////////////////////////
  ///
  ///
  Widget lignepanier(LigneDocCu ligneCu, int index) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          setState(() {
            articleID = ligneCu.articleId!;
            code.text = ligneCu.codeBar!;
            name.text = ligneCu.article!;
            qte.text = ligneCu.qty!.toString();
            remise.text = ligneCu.montantRemise!.toString();
            priceAchat.text = ligneCu.priceBuy!.toString();
            priceVente.text = ligneCu.priceSeller!.toString();
            editLigne = true;
            calMont();
            ligneIndex = index;
            FocusScope.of(context).requestFocus(qteFocus);
          });
        },
        onDoubleTap: () {
          setState(() {
            ligneIndex = index;
          });
          deleteLigne();
          resetForm();
        },
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(border: Border.all(color: Colors.black12)),
          child: Row(
            children: [
              textligne("${ligneCu.codeBar}", textAlign: TextAlign.left),
              textligne(
                "${ligneCu.article}",
                flex: 3,
                textAlign: TextAlign.left,
              ),
              textligne("${ligneCu.qty}"),
              textligne(oCcy.format(ligneCu.priceBuy)),
              textligne(oCcy.format(ligneCu.priceSeller)),
              textligne(oCcy.format(ligneCu.montantRemise)),
              textligne(oCcy.format(ligneCu.total)),
            ],
          ),
        ),
      ),
    );
  }

  double calTotaux() {
    double total = lignes.fold(0, (sum, ligne) => sum + ligne.total!);

    return total;
  }

  double qteTotaux() {
    double total = lignes.fold(0, (sum, ligne) => sum + ligne.qty!);

    return total;
  }

  double calRemise() {
    return lignes.fold(0, (sum, ligne) => sum + ligne.montantRemise!);
  }

  double calQty() {
    return lignes.fold(0, (sum, ligne) => sum + ligne.qty!);
  }

  void calMont() async {
    double remiseM = 0;
    double montantTTC = double.parse(priceVente.text) * double.parse(qte.text);
    if (remise.text.contains("%")) {
      tauxremise = double.parse(remise.text.replaceAll("%", ""));
      remiseM = (tauxremise / 100) * montantTTC;
    } else {
      remiseM = double.parse(remise.text);
    }
    montantRemise = remiseM;
    double mont = montantTTC - remiseM;
    setState(() {
      montantNet.text = mont.toString();
    });
  }

  //
  void addLigne() async {
    bool ischeckStock = await saleNegative();
    stockArticleCurrent =
        widget.documentId.isNotEmpty
            ? await articleStockWithoutDocId(articleID, widget.documentId)
            : stockArticleCurrent;
    if (!ischeckStock &&
        stockArticleCurrent < double.parse(qte.text) &&
        widget.typeDoc == 32 &&
        isStock == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Erreur quanté saisie est superieur au stock disponible",
          ),
        ),
      );
    } else {
      LigneDocCu currentLigne = lignes.firstWhere(
        (ligne) => ligne.articleId == articleID,
        orElse: () => LigneDocCu(articleId: '', isStock: isStock),
      );
      if (currentLigne.articleId != "") {
        setState(() {
          currentLigne.qty =
              double.parse(qte.text) + (!editLigne ? currentLigne.qty! : 0.0);
          currentLigne.montantRemise =
              montantRemise; //double.parse(remise.text);
          currentLigne.priceBuy = double.parse(priceAchat.text);
          currentLigne.priceSeller = double.parse(priceVente.text);
          currentLigne.tauxRemise = tauxremise;
          currentLigne.total =
              currentLigne.qty! * currentLigne.priceSeller! -
              currentLigne.montantRemise!;
          sumTotal = calTotaux();
          sumRemise = calRemise();
          qteTotal = qteTotaux();
          netPay = sumRemise + sumTotal;
          editLigne = false;
        });
      } else {
        final ligne = LigneDocCu(
          articleId: articleID,
          codeBar: code.text,
          article: name.text,
          qty: double.parse(qte.text),
          tauxRemise: tauxremise,
          montantRemise: montantRemise,
          priceBuy: double.parse(priceAchat.text),
          priceSeller: double.parse(priceVente.text),
          total: double.parse(montantNet.text),
          isStock: isStock,
        );
        setState(() {
          lignes.add(ligne);
          sumTotal = calTotaux();
          sumRemise = calRemise();
          qteTotal = qteTotaux();
        });
      }
      calTaxe();
      resetForm();
    }
  }

  void calTaxe() {
    setState(() {
      montTva = compTva != 0 && stTva == 1 ? (compTva / 100) * calTotaux() : 0;
      montantAirsi =
          tauxAIRSI != 0 && stAirsi == 1 ? (tauxAIRSI / 100) * calTotaux() : 0;
      montantTTC = sumTotal + montTva + montantAirsi;
      netPay = montantTTC;
    });
  }

  void deleteLigne() {
    if (ligneIndex != -1) {
      setState(() {
        lignes.removeAt(ligneIndex);
        ligneIndex = -1;
        if (lignes.isNotEmpty) {
          calMont();
        }
      });
    }
  }

  void resetForm() {
    code.text =
        name.text =
            qte.text =
                priceAchat.text =
                    priceVente.text = remise.text = montantNet.text = "";
  }
}
