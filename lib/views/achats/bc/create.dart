import 'package:whataa/components/constant_function.dart';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/fournisseur_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/function_helpers/convertToNumber.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/views/achats/bc/index.dart';
import 'package:whataa/views/achats/bl/index.dart';
import 'package:whataa/views/achats/facture/index.dart';
import 'package:whataa/views/achats/retour/index.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../controllers/document_controller.dart';
import '../../../models/reglement_documents.dart';

class BCFournisseurCreatePage extends StatefulWidget {
  String documentId, typeDocument;
  int typeDoc;
  BCFournisseurCreatePage({
    super.key,
    required this.documentId,
    required this.typeDocument,
    required this.typeDoc,
  });

  @override
  State<BCFournisseurCreatePage> createState() =>
      _BCFournisseurCreatePageState();
}

class _BCFournisseurCreatePageState extends State<BCFournisseurCreatePage> {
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

  //reglement
  TextEditingController numReg = TextEditingController();
  TextEditingController montantReg = TextEditingController(text: "0");
  TextEditingController commentReg = TextEditingController();

  //fournisseur
  TextEditingController nb_commerce = TextEditingController();
  TextEditingController phone_mobil = TextEditingController();
  TextEditingController addressEmail = TextEditingController();

  TextEditingController faxe = TextEditingController();
  TextEditingController searchArt = TextEditingController();
  FocusNode searchArctFocus = FocusNode();

  String table = "clients",
      _date_english_creat = "",
      fournisseur_id = "",
      mode_paiement_id = "",
      caisse_id = "",
      depot_id = "";
  FocusNode qteFocus = FocusNode();
  List<LigneDocCu> lignes = [];
  int ligneIndex = -1;
  List<Map<String, dynamic>> fournisseurs = [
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
  double montTva = 0;
  double montantAirsi = 0;
  double montantTTC = 0, stockArticleCurrent = 0;
  int isStock = 1;

  final oCcy = NumberFormat("#,###.##", "fr");
  String articleID = "";

  late List<Map<String, dynamic>> articleDefaults = [
    {'': 'Choisir'},
  ];

  bool editLigne = false, changePrice = false;
  List<Map<String, dynamic>> _articles = [];
  Map<String, dynamic> selectArticles = {};
  void loadData() async {
    String docType = "";
    switch (widget.typeDoc) {
      case 1:
        docType = "FA";
        break;
      case 12:
        docType = "BC";
        break;
      case 13:
        docType = "BL";
      case 14:
        docType = "RMF";
        break;
      default:
    }
    getDateCreation(selectedDate);
    var art = await articleAll(" ", depot_id);
    var fours = await fournisseurAll();
    var cod = await numeroDocumentTable(widget.typeDoc, docType);
    var modes = await familleAll("mode_paiements");
    var caiss = await familleAll("caisses");
    var deps = await depotAllByDefaut();
    var regleNum = await lastIdTable('reglements', 'REG');
    compTva = await getCompagnyTva();
    setState(() {
      numeroDocument.text = cod;
      fournisseurs.addAll(fours);
      _articles.addAll(art);
      modePaiments.addAll(modes);
      caisses.addAll(caiss);
      caisse_id = caiss.isNotEmpty ? caiss[0]['id'] : "";
      mode_paiement_id = modes.isNotEmpty ? modes[0]['id'] : "";
      numReg.text = regleNum;
      typeDocument.text = widget.typeDocument;
      depot_id = deps.first['id'];
      depots = deps;
      if (compTva != 0) {
        stTva = 1;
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
      _date_english_creat = DateFormat("yyyy-MM-dd").format(picked);
      dateCreation.text = DateFormat("dd/MM/yyyy").format(picked);
    });
  }

  void refreshArticles(String search) async {
    var art = await articleAll(search, depot_id);
    setState(() {
      _articles = art;
    });
  }

  //
  void editForm() async {
    var doc = await documentById(documentId: widget.documentId);
    var fours = await fournisseurAll();
    var modes = await familleAll("mode_paiements");
    var caiss = await familleAll("caisses");
    var deps = await depotAllByDefaut();
    var lign = await ligneDocumentById(documentId: widget.documentId);
    getDateCreation(DateTime.parse(doc['document_date']));
    compTva = await getCompagnyTva();

    setState(() {
      numeroDocument.text = doc['document_num'];
      fournisseurs.addAll(fours);
      modePaiments.addAll(modes);
      caisses.addAll(caiss);
      typeDocument.text = widget.typeDocument;
      fournisseur_id = doc['fournisseur_id'];
      nb_commerce.text = doc['nb_commerce'];
      phone_mobil.text = doc['phone_mobil'];
      addressEmail.text = doc['address_mail'];
      depot_id = doc['depot_id'];
      lignes = lign;
      netPay = doc['montant_net'];
      sumRemise = doc['montant_remise'];
      sumTotal = calTotaux();
      montTva = doc['montant_tva'];
      montantAirsi = doc['montant_airsi'];
      montantTTC = doc['montant_ttc'];
      depots = deps;
      stTva = (compTva != 0 && doc["montant_tva"] != 0) ? 1 : 0;
    });
    refreshArticles(" ");
  }

  void searchArticle(String value) async {
    var art = await articleSearch(value, depot_id);
    if (art.length == 1) {
      setState(() {
        articleID = art[0]['id'];
        code.text = art[0]['code_bar'];
        name.text = art[0]['name'];
        qte.text = '1';
        remise.text = "0";
        priceAchat.text = art[0]['price_buy'].toString();
        priceVente.text = art[0]['price_seller'].toString();
        stockArticleCurrent = double.parse(art[0]['stock'].toString());
        isStock = int.parse(art[0]['is_stock'].toString());

        calMont();
      });
      FocusScope.of(context).requestFocus(qteFocus);
    } else {
      _articles = art;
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

  Future<void> storeReg(String docId) async {
    var reg = Reglement(
      id: const Uuid().v4(),
      user_id: await userCurrentId(),
      document_id: docId,
      caisse_id: caisse_id,
      boutique_id: await getBoutiqueId(),
      reglement_num: numReg.text,
      reglement_date: _date_english_creat,
      montant:
          widget.typeDoc == 14 ? -1 * netPay : double.parse(montantReg.text),
      fournisseur_id: fournisseur_id,
      mode_paiement_id: mode_paiement_id,
      synchronise: 0,
    );
    await reglementInsert(reg);
    var regleDoc = ReglementDocument(
      id: const Uuid().v4(),
      reglement_id: reg.id,
      document_id: docId,
      synchronise: 0,
      montant: double.parse(montantReg.text),
    );
    await constantInsert(regleDoc, 'reglement_documents');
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
      fournisseur_id: fournisseur_id,
      client_id: "",
      document_date: _date_english_creat,
      depot_id: depot_id,
      boutique_id: await getBoutiqueId(),
      synchronise: 0,
    );

    double qteMvtStock = 0;

    List<LigneDocument> ligs =
        lignes.map((ligne) {
          if (widget.typeDoc == 13 || widget.typeDoc == 1) {
            qteMvtStock = ligne.qty!;
          } else if (widget.typeDoc == 14) {
            qteMvtStock = -1 * ligne.qty!;
          }
          if (ligne.changePrice != null) {
            changePriceAchact(
              ligne.articleId!,
              ligne.priceBuy!,
              ligne.priceSeller!,
              ligne.qty!,
            );
          }
          return LigneDocument(
            id: const Uuid().v4(),
            document_id: doc.id,
            article_id: ligne.articleId,
            prix_achat_ttc: ligne.priceBuy,
            prix_vente_ttc: ligne.priceSeller,
            qte: ligne.qty,
            qte_mvt_stock: qteMvtStock,
            taux_remise: tauxremise,
            montant_ttc: ligne.priceBuy! * ligne.qty!,
            montant_net: ligne.total,
            montant_remise: ligne.montantRemise,
            achever: 0,
            synchronise: 0,
          );
        }).toList();

    if (widget.documentId != "") {
      await resetLigneDocuments(documentId: widget.documentId);
    }
   // await saveDocumentWithLignes(doc, ligs);

    if (double.parse(montantReg.text) > 0 &&
        formRegKey.currentState!.validate()) {
      await storeReg(doc.id!);
    }
    if (widget.typeDoc == 1) {
      var reste = await documentReste(doc.id!);
      if (double.parse(reste['reste'].toString()) != 0) {
        for (var versement in await getVersementNoFournisseur(fournisseur_id)) {
          await regleWithVersement(
            fournisseur_id,
            doc.id,
            reste['reste'],
            versement['montant_reste'],
            versement['reg_id'],
          );
          reste = await documentReste(doc.id!);
          if (double.parse(reste['reste'].toString()) == 0) {
            break;
          }
        }
      }
    }
    switch (widget.typeDoc) {
      case 12:
        Navigator.of(context).pushNamed("/achats/bc");
        break;
      case 13:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BLFournisseurIndexPage()),
        );
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FAFournisseurIndexPage()),
        );
        break;
      case 14:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RetourFournisseurIndexPage()),
        );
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
                        controller: searchArt,
                        focusNode: searchArctFocus,
                        onChanged: (value) async {
                          var art = await articleSearch(value, depot_id);
                          if (art.length == 1) {
                            articleFound(art[0]);
                            Navigator.of(context).pop(context);
                          } else {
                            setState(() {
                              _articles = art;
                            });
                          }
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
                            flex: 3,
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
                                selectArticles = _articles[index];
                                articleFound(selectArticles);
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
                                      flex: 2,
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
                                        oCcy.format(
                                          _articles[index]['price_buy'],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        oCcy.format(
                                          _articles[index]['price_seller'],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        _articles[index]['stock'].toString(),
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
      backgroundColor: const Color.fromARGB(255, 152, 152, 164),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width / 1.1,
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.red),
            borderRadius: BorderRadius.circular(10),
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
                            textField(numeroDocument, 'Numéro de document', 1),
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
                                  refreshArticles(" ");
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
                                                child: Text('${item['name']}'),
                                              ),
                                        )
                                        .toList(),
                              ),
                            ),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                decoration: const InputDecoration(
                                  label: Text("Facturation de TVA"),
                                  border: OutlineInputBorder(),
                                ),
                                value: stTva,
                                onChanged: (int? newValue) async {
                                  setState(() {
                                    stTva = newValue!;
                                  });
                                  calTaxe();
                                },
                                items: const [
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text('Non'),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text('Oui'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  label: Text("Fournisseurs"),
                                  border: OutlineInputBorder(),
                                ),
                                value: fournisseur_id,
                                onChanged: (String? newValue) async {
                                  if (newValue!.isNotEmpty) {
                                    var fournisseu = await fournisseurBy(
                                      newValue,
                                    );
                                    setState(() {
                                      nb_commerce.text =
                                          fournisseu['nb_commerce'] ?? '';
                                      phone_mobil.text =
                                          fournisseu['phone_mobil'] ?? '';
                                      addressEmail.text =
                                          fournisseu['address_mail'] ?? '';
                                    });
                                  }
                                  setState(() {
                                    fournisseur_id = newValue;
                                  });
                                },
                                validator:
                                    (value) =>
                                        (value == "")
                                            ? 'Champ obligatoire '
                                            : null,
                                items:
                                    fournisseurs
                                        .map<DropdownMenuItem<String>>(
                                          (Map<String, dynamic> item) =>
                                              DropdownMenuItem<String>(
                                                value: item['id'].toString(),
                                                child: Text(
                                                  '${item['denomination']}',
                                                ),
                                              ),
                                        )
                                        .toList(),
                              ),
                            ),
                            textField(
                              nb_commerce,
                              'RCC',
                              1,
                              isDisabled: true,
                              required: false,
                            ),
                            textField(
                              phone_mobil,
                              'Téléphone',
                              1,
                              isDisabled: true,
                              required: false,
                            ),
                            textField(
                              addressEmail,
                              'Adresse email',
                              1,
                              isDisabled: true,
                              required: false,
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
                            textFieldQte(qte, 'Quantité', 1, required: false),
                            textFieldPrice(priceAchat, 'Prix achat'),
                            textFieldPrice(priceVente, 'Prix vente'),
                            textFieldRemise(remise, 'Remise'),
                            textFieldNet(montantNet, 'Montant'),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.typeDocument,
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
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
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                          height: MediaQuery.of(context).size.height / 2.5,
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
                            Expanded(
                              flex: 2,
                              child:
                                  widget.documentId.isEmpty &&
                                          widget.typeDoc == 1
                                      ? Container(
                                        padding: const EdgeInsets.only(
                                          right: 90,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                textField(numReg, "Numéro", 1),
                                                Expanded(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    child: DropdownButtonFormField<
                                                      String
                                                    >(
                                                      decoration:
                                                          const InputDecoration(
                                                            label: Text(
                                                              "Caisse",
                                                            ),
                                                            border:
                                                                OutlineInputBorder(),
                                                          ),
                                                      value: caisse_id,
                                                      onChanged: (
                                                        String? newValue,
                                                      ) async {
                                                        setState(() {
                                                          caisse_id = newValue!;
                                                        });
                                                      },
                                                      validator:
                                                          (value) =>
                                                              (value == "")
                                                                  ? 'Champ obligatoire '
                                                                  : null,
                                                      items:
                                                          caisses
                                                              .map<
                                                                DropdownMenuItem<
                                                                  String
                                                                >
                                                              >(
                                                                (
                                                                  Map<
                                                                    String,
                                                                    dynamic
                                                                  >
                                                                  item,
                                                                ) => DropdownMenuItem<
                                                                  String
                                                                >(
                                                                  value:
                                                                      item['id']
                                                                          .toString(),
                                                                  child: Text(
                                                                    '${item['name']}',
                                                                  ),
                                                                ),
                                                              )
                                                              .toList(),
                                                    ),
                                                  ),
                                                ),
                                                //textField(faxe, "Caisse", 1),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                textFieldDigital(
                                                  montantReg,
                                                  "Montant",
                                                  1,
                                                ),
                                                Expanded(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    child: DropdownButtonFormField<
                                                      String
                                                    >(
                                                      style: const TextStyle(
                                                        height: 0.5,
                                                        color: Colors.black,
                                                      ),
                                                      decoration:
                                                          const InputDecoration(
                                                            label: Text(
                                                              "Mode de paiement",
                                                            ),
                                                            border:
                                                                OutlineInputBorder(),
                                                          ),
                                                      value: mode_paiement_id,
                                                      onChanged: (
                                                        String? newValue,
                                                      ) async {
                                                        setState(() {
                                                          mode_paiement_id =
                                                              newValue!;
                                                        });
                                                      },
                                                      validator:
                                                          (value) =>
                                                              (value == "")
                                                                  ? 'Champ obligatoire '
                                                                  : null,
                                                      items:
                                                          modePaiments
                                                              .map<
                                                                DropdownMenuItem<
                                                                  String
                                                                >
                                                              >(
                                                                (
                                                                  Map<
                                                                    String,
                                                                    dynamic
                                                                  >
                                                                  item,
                                                                ) => DropdownMenuItem<
                                                                  String
                                                                >(
                                                                  value:
                                                                      item['id']
                                                                          .toString(),
                                                                  child: Text(
                                                                    '${item['name']}',
                                                                  ),
                                                                ),
                                                              )
                                                              .toList(),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            /*   Row(
                                                children: [
                                                  textField(commentReg,
                                                      "Commentaire", 1,
                                                      required: false)
                                                ],
                                              ) */
                                          ],
                                        ),
                                      )
                                      : const SizedBox(),
                            ),
                            Expanded(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 0,
                                ),
                                child: Column(
                                  children: [
                                    compTva != 0 && stTva == 1
                                        ? Row(
                                          children: [
                                            Expanded(
                                              child: Container(
                                                padding: const EdgeInsets.only(
                                                  left: 5,
                                                  right: 5,
                                                ),
                                                child: Text(
                                                  'TVA $compTva%: ',
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: SizedBox(
                                                width: double.infinity,
                                                child: Text(
                                                  oCcy.format(montTva),
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                        : const SizedBox(),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.only(
                                              left: 5,
                                            ),
                                            child: const Text(
                                              'Montant HT : ',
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
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: Colors.greenAccent,
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                              ),
                                              child: Text(
                                                oCcy.format(sumTotal),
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
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            child: const Text(
                                              'Remise : ',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 3,
                                            ),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              color: Colors.orange,
                                            ),
                                            padding: const EdgeInsets.all(5),
                                            child: Text(
                                              oCcy.format(sumRemise),
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            child: const Text(
                                              'Montant net : ',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 0,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              color: Colors.red,
                                            ),
                                            padding: const EdgeInsets.all(5),
                                            child: Text(
                                              oCcy.format(netPay),
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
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
                                                case 1:
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) =>
                                                              const FAFournisseurIndexPage(),
                                                    ),
                                                  );
                                                  break;
                                                case 12:
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) =>
                                                              const BCFournisseurIndexPage(),
                                                    ),
                                                  );
                                                  break;
                                                case 13:
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) =>
                                                              const BLFournisseurIndexPage(),
                                                    ),
                                                  );
                                                  break;
                                                case 14:
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) =>
                                                              const RetourFournisseurIndexPage(),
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
                                                  if (double.parse(
                                                        montantReg.text
                                                            .toString(),
                                                      ) <=
                                                      netPay) {
                                                    storeDocument();
                                                  } else {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Erreur: montant réglé superieur à la facture',
                                                        ),
                                                      ),
                                                    );
                                                  }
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
            calMont();
            ligneIndex = index;
            editLigne = true;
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

  double calRemise() {
    return lignes.fold(0, (sum, ligne) => sum + ligne.montantRemise!);
  }

  double calQty() {
    return lignes.fold(0, (sum, ligne) => sum + ligne.qty!);
  }

  //
  void addLigne() {
    if (widget.typeDoc == 14 &&
        stockArticleCurrent < double.parse(qte.text.replaceAll(',', '.')) &&
        isStock == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Désolé la quantité de retour est supérieur au stock"),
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
              double.parse(qte.text.replaceAll(',', '.')) +
              (!editLigne ? currentLigne.qty! : 0.0);
          currentLigne.montantRemise =
              montantRemise; //double.parse(remise.text);
          currentLigne.priceBuy = double.parse(priceAchat.text);
          currentLigne.priceSeller = double.parse(priceVente.text);
          currentLigne.tauxRemise = tauxremise;
          currentLigne.changePrice = changePrice ? 1 : 0;
          currentLigne.total =
              currentLigne.qty! * currentLigne.priceBuy! -
              currentLigne.montantRemise!;
          sumTotal = calTotaux();
          sumRemise = calRemise();
          editLigne = false;
          netPay = sumRemise + sumTotal;
        });
      } else {
        final ligne = LigneDocCu(
          articleId: articleID,
          codeBar: code.text,
          article: name.text,
          qty: double.parse(qte.text.replaceAll(',', '.')),
          tauxRemise: tauxremise,
          montantRemise: montantRemise,
          priceBuy: double.parse(priceAchat.text),
          priceSeller: double.parse(priceVente.text),
          total: double.parse(montantNet.text),
          isStock: isStock,
          changePrice: changePrice ? 1 : 0,
        );
        setState(() {
          lignes.add(ligne);
          sumTotal = calTotaux();
          sumRemise = calRemise();
        });
      }

      calTaxe();
      resetForm();
    }
  }

  void calTaxe() {
    setState(() {
      montTva = compTva != 0 && stTva == 1 ? (compTva / 100) * calTotaux() : 0;
      montantTTC = sumTotal + montTva + montantAirsi;
      netPay = montantTTC;
    });
  }

  void deleteLigne() {
    if (ligneIndex != -1) {
      setState(() {
        lignes.removeAt(ligneIndex);
        ligneIndex = -1;
        calMont();
      });
    }
  }

  void resetForm() {
    changePrice = false;
    code.text =
        name.text =
            qte.text =
                priceAchat.text =
                    priceVente.text = remise.text = montantNet.text = "";
  }

  Widget textligne(
    String donne, {
    int flex = 1,
    TextAlign textAlign = TextAlign.right,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Text(
          donne,
          style: const TextStyle(fontWeight: FontWeight.bold),
          textAlign: textAlign,
        ),
      ),
    );
  }

  Widget headerTable(
    String label, {
    int flex = 1,
    TextAlign align = TextAlign.right,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(
          border: Border.symmetric(vertical: BorderSide(color: Colors.white)),
        ),
        child: Text(
          label,
          textAlign: align,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget textField(
    TextEditingController controller,
    String name,
    int flex, {
    TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          style: const TextStyle(height: 1),
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  //
  Widget textFieldDigital(
    TextEditingController controller,
    String name,
    int flex, {
    TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          style: const TextStyle(height: 1),
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget textFieldLigne(
    TextEditingController controller,
    String name,
    int flex,
    Function function, {
    TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          onChanged: (value) {
            function(value);
          },
          onFieldSubmitted: (value) {
            searchArt.text = value;
            FocusScope.of(context).requestFocus(searchArctFocus);
            setState(() {});
            showAlertCustomer();
          },
          style: const TextStyle(height: 1),
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  void calMont() async {
    double remiseM = 0;
    double montantTTC =
        double.parse(priceAchat.text) *
        double.parse(qte.text.replaceAll(',', '.'));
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
  Widget textFieldQte(
    TextEditingController controller,
    String name,
    int flex, {
    TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          focusNode: qteFocus,
          onChanged: (value) {
            if (value.isNotEmpty) {
              calMont();
            }
          },
          onFieldSubmitted: (value) {
            if (double.parse(qte.text) > 0 && articleID != "") {
              addLigne();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Veuillez choisir un article")),
              );
            }
          },
          keyboardType: TextInputType.number,
          inputFormatters: [DecimalTextInputFormatter()],
          style: const TextStyle(height: 1),
          controller: controller,
          readOnly: isDisabled,
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget textFieldRemise(TextEditingController controller, String name) {
    return Expanded(
      flex: 1,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          onChanged: (value) {
            if (value.isNotEmpty) {
              calMont();
            }
          },
          onFieldSubmitted: (value) {
            if (double.parse(qte.text) > 0 && articleID != "") {
              addLigne();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Veuillez choisir un article")),
              );
            }
          },
          style: const TextStyle(height: 1),
          controller: controller,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  // test montant
  Widget textFieldNet(TextEditingController controller, String name) {
    return Expanded(
      flex: 1,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          style: const TextStyle(
            height: 1,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          controller: controller,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget textFieldPrice(TextEditingController controller, String name) {
    return Expanded(
      flex: 1,
      child: Container(
        padding: const EdgeInsets.all(2),
        child: TextFormField(
          onChanged: (value) {
            if (value.isNotEmpty) {
              calMont();
              changePrice = true;
            }
          },
          onFieldSubmitted: (value) {
            if (double.parse(qte.text) > 0 && articleID != "") {
              addLigne();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Veuillez choisir un article")),
              );
            }
          },
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(height: 1),
          controller: controller,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
