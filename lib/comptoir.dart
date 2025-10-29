import 'dart:io';

import 'package:flutter_multi_formatter/formatters/currency_input_formatter.dart';
import 'package:flutter_multi_formatter/formatters/money_input_enums.dart';
import 'package:pdf/pdf.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/comptoir_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/client.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/views/ticket/ticket.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:uuid/uuid.dart';

import 'api/function_api.dart';

class ComptoirPage extends StatefulWidget {
  const ComptoirPage({super.key});

  @override
  State<ComptoirPage> createState() => _ComptoirPageState();
}

class _ComptoirPageState extends State<ComptoirPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> _articles = [];
  List<LigneDocCu> _lignes = [];
  List<LigneDocCu> ligneTickets = [];
  List<Map<String, dynamic>> clients = [];
  List<Map<String, dynamic>> docAttentes = [];
  Map<String, dynamic> docAttentCurrent = {};
  double sumTotal = 0;

  final TextEditingController _monaisTxt = TextEditingController();
  final TextEditingController _especeTxt = TextEditingController();
  TextEditingController codeBar = TextEditingController();
  TextEditingController designation = TextEditingController();
  Map<String, dynamic> compagny = {}, client = {};
  String userName = "", logo = "";
  var docCreate;
  String name = "",
      email = "",
      client_id = "",
      reglement_num = "",
      document_num = "",
      monnais = "",
      dateToday = "",
      depotId = "";
  String categoryLicence = "";
  int selectedIndex = -1, selectedAttent = -1;
  double stockArticleCurrent = 0, mtnRemiseGlobal = 0;
  bool ischeckStock = false;
  bool isTicket = false;
  FocusNode searchFocus = FocusNode();
  final List<Map<String, dynamic>> modePaiments = [];
  String? modePaimentId;
  List<dynamic> customerTicket = [];
  String device = "", userRole = "";
  bool loading = false, isRemiseGlobal = false;

  void _getData() async {
    getDateCreation(selectedDate);
    var nam = await userCurrent();
    List<Map<String, dynamic>> at = await articleComptoirs("", nam[7], "");
    var clien = await clientDefault();
    var regleNum = await lastIdTable('reglements', 'REGC');
    var cod = await numeroDocumentTable(2, "FAC");
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    var modes = await constantAll(table: "mode_paiements");
    ischeckStock = await saleNegative();
    var catLicen = await getCategoryLicence();
    device = await getDevise();

    setState(() {
      reglement_num = regleNum;
      document_num = cod;
      client_id = clien['clientId'];
      client = clien;
      _articles.addAll(at);
      name = nam[1];
      email = nam[2];
      depotId = nam[7];
      logo = compa['logo'];
      userRole = nam[6];
      compagny = compa;
      userName = nam[1];
      modePaiments.addAll(modes);
      modePaimentId = modes.first['id'];
      categoryLicence = catLicen;
    });
    FocusScope.of(context).requestFocus(searchFocus);
  }

  void getDateCreation(DateTime picked) async {
    setState(() {
      selectedDate = picked;
      dateToday = DateFormat("yyyy-MM-dd").format(picked);
    });
  }

  DateTime selectedDate = DateTime.now();

  void _storeDocument(int attente) async {
    setState(() {
      loading = true;
    });
    var uuid = const Uuid().v4();
//--------------------------------------------------

Document document = Document(
      id: uuid,
      user_id: await getUserId(),
      document_date: dateToday,
      document_num: document_num,
      client_id: client_id,
      fournisseur_id: "",
      depot_id: depotId.isEmpty ? await getdepotDefautId() : depotId,
      type_doc: attente == 0 ? 2 : 0,
      boutique_id: await getBoutiqueId(),
      montant_net: sumTotal,
      montant_ttc: calTotauxTTC(),
      montant_airsi: 0,
      montant_tva: 0,
      attente: attente,
      montant_remise: calRemise(),
      nombre_article: calQty(),
      commentaire: 'Vente au comptoir',
      montant_client:
          _especeTxt.text.isNotEmpty
              ? double.parse(_especeTxt.text.replaceAll(' ', ""))
              : 0,
      regler: 1,
      synchronise: 0,
    );

    List<LigneDocument> lignes =
        _lignes.map((ligne) {
          return LigneDocument(
            id: const Uuid().v4(),
            document_id: document.id,
            article_id: ligne.articleId,
            prix_achat_ttc: ligne.priceBuy,
            prix_vente_ttc: ligne.priceSeller,
            qte: ligne.qty,
            qte_mvt_stock:
                (attente == 0 && ligne.isStock == 1) ? -1 * ligne.qty! : 0,
            taux_remise: 0,
            montant_ttc: ligne.priceSeller! * ligne.qty!,
            montant_net: ligne.total,
            montant_remise: ligne.montantRemise,
            achever: 1,
            synchronise: 0,
          );
        }).toList();

    // Sauvegarde optimisée
    if (docAttentCurrent.isNotEmpty) {
      await documentDelete(docAttentCurrent['id']);
    }
   // await saveDocumentWithLignes(document, lignes);
    if (attente == 0) {
      var regleInfo = {
        'docId': document.id,
        'reglement_num': reglement_num,
        'dateToday': dateToday,
        'sumTotal': sumTotal,
        'client_id': client_id,
        'modePaimentId': modePaimentId,
      };
      await storeReg(regleInfo);
      prinTicketFast();
    }
    resetComptoir();

    docCreate = document;
    ligneTickets = _lignes;
    monnais = _monaisTxt.text;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opération effectué avec succès')),
    );
   
  }

  void calMonais() {
    if (_especeTxt.text.isNotEmpty) {
      setState(() {
        _monaisTxt.text =
            oCcy
                .format(
                  (double.parse(_especeTxt.text.replaceAll(' ', '')) -
                      sumTotal),
                )
                .toString();
      });
    }
  }

  void resetComptoir() async {
    List<Map<String, dynamic>> at = await articleComptoirs("", depotId, "");
    var docNum = await numeroDocumentTable(2, "FAC");
    var regleNum = await lastIdTable('reglements', 'REGC');

    setState(() {
      document_num = docNum;
      reglement_num = regleNum;
      sumTotal = 0;
      _lignes = [];
      _especeTxt.text = "";
      _monaisTxt.text = "";
      designation.text = "";
      _articles = at;
      loading=false;
    });
    FocusScope.of(context).requestFocus(searchFocus);
  }

  void valideEnter() async {
    var mon = _monaisTxt.text.replaceAll(RegExp(r'[^\d.,-]'), "");
    if (mon.isNotEmpty) {
      if (double.parse(mon.replaceAll(",", ".")) >= 0.0) {
        _storeDocument(0);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Désolé espèce client doit être superieur au montant la facture',
            ),
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _getData();
  }

  void prinTicketFast() async {
    //  List<Printer> printers = await Printing.listPrinters();
    await Printing.layoutPdf(
      onLayout:
          (PdfPageFormat format) async => await ticketCaisse(
            compagny,
            client,
            docCreate,
            ligneTickets,
            monnais,
            customerTicket,
            userName,
          ),
      // printer: printers.first, // Sélectionne ton imprimante thermique ici
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () async {
            var nam = await userCurrent();
            if (nam[6] == '1') {
              Navigator.of(context).pushNamed('/dashboard');
            } else {
              confirmeLogout(context);
              /*  Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) =>
                          CloturePage(compagny: compagny, userName: userName),
                ),
              ); */
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('Vente au comptoir '),
                      categoryLicence.isNotEmpty && categoryLicence != "1"
                          ? Container(
                            margin: const EdgeInsets.only(left: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey.withOpacity(0.2),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    synchroniseApi();
                                  },
                                  tooltip: "Synchroniser",
                                  icon: const Icon(Icons.sync),
                                ),
                                const SizedBox(width: 30),
                                IconButton(
                                  onPressed: () async {
                                    await actualiseData(await getUserId());
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Données actualisée avec succès',
                                        ),
                                      ),
                                    );
                                  },
                                  tooltip: "Actualiser",
                                  icon: const Icon(Icons.refresh),
                                ),
                              ],
                            ),
                          )
                          : const SizedBox(),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      var client = await clientComptoirs("");
                      setState(() {
                        clients = client;
                        selectedIndex = clients.indexWhere((element) {
                          return element['id'] == client_id;
                        });
                      });
                      showAlertCustomer();
                    },
                    child: Text(
                      "${client['denomination']}".toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(email, style: const TextStyle(color: Colors.black)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              child: Image.asset('assets/icons/arbre.png', fit: BoxFit.contain),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Article',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Quantité',
                          style: TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.left,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Remise',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Prix',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Total',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(),
                    ],
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height / 1.8 + 10,
                    child: SingleChildScrollView(
                      child:
                          _lignes.isNotEmpty
                              ? Column(
                                children: [
                                  ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    itemCount: _lignes.length,
                                    itemBuilder: (BuildContext context, index) {
                                      TextEditingController qtyController =
                                          TextEditingController(
                                            text: _lignes[index].qty.toString(),
                                          );
                                      TextEditingController remiseController =
                                          TextEditingController(
                                            text:
                                                _lignes[index].montantRemise
                                                    .toString(),
                                          );
                                      return _rowCard(
                                        _lignes[index].article!,
                                        qtyController,
                                        remiseController,
                                        _lignes[index].priceSeller!,
                                        _lignes[index].total!,
                                        _lignes[index],
                                        () {
                                          setState(() {
                                            _lignes.removeAt(index);
                                            sumTotal = calTotaux();
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ],
                              )
                              : const Text('Panier vide'),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(
                            0.1,
                          ), // Color of the shadow
                          spreadRadius: 10, // Spread radius
                          blurRadius: 7, // Blur radius
                          offset: const Offset(
                            0,
                            3,
                          ), // Offset in the x and y directions
                        ),
                      ],
                      borderRadius: BorderRadius.circular(4),
                      // border: Border.all(color: Colors.grey)
                      //  color: Colors.purple.withOpacity(0.1)
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'MONTANT DE LA FACTURE'.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.greenAccent,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  oCcy.format(sumTotal),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'ESPèce client '.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                keyboardType: TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                inputFormatters: [
                                  CurrencyInputFormatter(
                                    trailingSymbol: "",
                                    thousandSeparator: ThousandSeparator.Space,

                                    useSymbolPadding: false,
                                    onValueChange: (num value) {
                                      calMonais();
                                    },
                                  ),
                                ],
                                onFieldSubmitted: (value) {
                                  valideEnter();
                                },
                                controller: _especeTxt,
                                readOnly: false,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.purple.withOpacity(0.1),
                                  filled: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Monnaie client'.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: _monaisTxt,
                                readOnly: true,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.red.withOpacity(0.5),
                                  filled: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: akabtnColor(
                                  'Annuler',
                                  Colors.red,
                                  context,
                                  () {
                                    Navigator.of(
                                      context,
                                    ).pushNamed("/comptoir");
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: loading?Center(child: CircularProgressIndicator(),) :akabtnColor(
                                  'Valider',
                                  Colors.green,
                                  context,
                                  () async {
                                    valideEnter();
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child:loading?Center(child: CircularProgressIndicator(),) :akabtnColor(
                                  'Attente',
                                  Colors.orangeAccent,
                                  context,
                                  () async {
                                    if (_lignes.isNotEmpty) {
                                      _storeDocument(1);
                                    } else {
                                      FocusScope.of(
                                        context,
                                      ).requestFocus(searchFocus);
                                    }
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(0),
                                child: akabtnColor(
                                  'Restaurer',
                                  Colors.blueAccent,
                                  context,
                                  () async {
                                    var docAttente = await attenteDocuments();
                                    docAttentes = [];
                                    setState(() {
                                      docAttentes.addAll(docAttente);
                                    });
                                    showAttentDocument();
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: DropdownButton<String>(
                                  value: modePaimentId,
                                  hint: const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text('Mode Paiements'),
                                  ),
                                  isExpanded:
                                      true, // Makes the dropdown take full width
                                  items:
                                      modePaiments.map((
                                        Map<String, dynamic> item,
                                      ) {
                                        return DropdownMenuItem<String>(
                                          value: item['id'],
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(item['name']),
                                          ),
                                        );
                                      }).toList(),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      modePaimentId = newValue;
                                    });
                                  },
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
            ///////////////////////////
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: InputDecoration(
                            hintText: "Code ou Désignation",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(7),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            prefixIcon: const Icon(Icons.search),
                          ),
                          controller: designation,
                          onChanged: (value) async {
                            var art = await articleComptoirs(
                              value,
                              depotId,
                              "",
                            );
                            setState(() {
                              _articles = art;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 100),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 50),
                          child: TextFormField(
                            focusNode: searchFocus,
                            controller: codeBar,

                            onChanged: (value) async {
                              List<Map<String, dynamic>> at =
                                  await articleComptoirs("", depotId, value);
                              if (at.length == 1 && codeBar.text.isNotEmpty) {
                                _addLigne(
                                  at[0]['id']!,
                                  at[0]['name'],
                                  at[0]['price_buy'],
                                  at[0]['price_seller'],
                                  double.parse(at[0]['stock'].toString()),
                                  at[0]['is_stock'],
                                );
                                codeBar.text = "";
                                List<Map<String, dynamic>> att =
                                    await articleComptoirs("", depotId, "");
                                at = att;
                              }
                              setState(() {
                                _articles = at;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: "Bipez le Code barre ici",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              fillColor: Colors.purple.withOpacity(0.1),
                              filled: true,
                              suffixIcon: const Icon(Icons.barcode_reader),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width / 2 + 100,
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 200,
                              childAspectRatio: 0.9,
                              mainAxisSpacing: 5,
                              crossAxisSpacing: 5,
                            ),
                        itemCount: _articles.length,
                        itemBuilder: (BuildContext context, index) {
                          return _articleItem(
                            _articles[index]['id']!,
                            _articles[index]['image'] != ""
                                ? _articles[index]['image']
                                : logo,
                            _articles[index]['name'].toString(),
                            _articles[index]['price_buy'] ?? 0,
                            _articles[index]['price_seller'] ?? 0,
                            _articles[index]['stock'] != null
                                ? double.parse(
                                  _articles[index]['stock'].toString(),
                                )
                                : 0,
                            int.parse(_articles[index]['is_stock'].toString()),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showReduction(BuildContext context, LigneDocCu ligne) async {
    TextEditingController remise = TextEditingController();

    remise.text =
        ligne.montantRemise! > 0 ? ligne.montantRemise.toString() : '';
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                height: 100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Remise (ou avec %)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      autofocus: true,
                      controller: remise,
                      validator: (value) => value!.isEmpty?"Obligatoire":null,
                      onFieldSubmitted: (value) {
                        calRemiseLigne(remise, ligne);
                        Navigator.pop(context, 'Valider');
                      },
                      decoration: const InputDecoration(
                        
                        hintText: "Sasissez ici...",
                      ),
                    ),
                    SizedBox(
                      child: Row(
                        children: [
                          Checkbox(
                            value: isRemiseGlobal,
                            onChanged: (az) {
                              setState(() {
                                isRemiseGlobal = az!;
                              });
                            },
                          ),
                          Text(
                            "Appliquer sur tous les produits",
                            style: TextStyle(color: Colors.red, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Annuler');
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                calRemiseLigne(remise, ligne);
                Navigator.pop(context, 'Valider');
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }

  calRemiseLigne(TextEditingController remise, LigneDocCu ligne) async {
    if (remise.text=="") {
      return null;
    }
    double tauxremise =
        remise.text.contains("%")
            ? double.parse(remise.text.replaceAll("%", ""))
            : 0;
    double remiseM =
        tauxremise != 0
            ? (tauxremise / 100) * ligne.total!
            : double.parse(remise.text);

    if (isRemiseGlobal) {
      for (var lig in _lignes) {
        remiseM =
            tauxremise != 0
                ? (tauxremise / 100) * (lig.priceSeller!*lig.qty!)
                : double.parse(remise.text);
        lig.montantRemise = remiseM;
        lig.total = lig.priceSeller!*lig.qty! - remiseM;
      }
      setState(() {
        sumTotal = calTotaux();
      });
    } else {
      setState(() {
        ligne.montantRemise = remiseM;
        ligne.total = ligne.qty!*ligne.priceSeller! - remiseM;
        sumTotal = calTotaux();
      });
    }
  }

  Future<void> showQty(BuildContext context, LigneDocCu ligne) async {
    TextEditingController qty = TextEditingController();

    qty.text = ligne.qty! > 0 ? ligne.qty.toString() : '';
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Quantité'),
          content: TextField(
            autofocus: true,
            controller: qty,
            onChanged: (value) {},
            decoration: const InputDecoration(hintText: "Sasissez ici..."),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Annuler');
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                var stockAt = await articleStockById(ligne.articleId!);
                if (!ischeckStock &&
                    stockAt < double.parse(qty.text.replaceAll(',', '.'))) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Erreur quantité non disponible en stock"),
                    ),
                  );
                } else {
                  setState(() {
                    ligne.qty = double.parse(qty.text.replaceAll(',', '.'));
                    ligne.total =
                        ligne.qty! * ligne.priceSeller! - ligne.montantRemise!;
                    sumTotal = calTotaux();
                  });
                }

                Navigator.pop(context, 'Valider');
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }

  double calTotaux() {
    return _lignes.fold(0, (sum, ligne) => sum + ligne.total!);
  }

  double calTotauxTTC() {
    return _lignes.fold(
      0,
      (sum, ligne) => sum + (ligne.qty! * ligne.priceSeller!),
    );
  }

  double calRemise() {
    return _lignes.fold(0, (sum, ligne) => sum + ligne.montantRemise!);
  }

  double calQty() {
    return _lignes.fold(0, (sum, ligne) => sum + ligne.qty!);
  }

  Row _rowCard(
    String article,
    TextEditingController qtyController,
    TextEditingController remiseController,
    double price,
    double total,
    LigneDocCu ligne,
    Function function,
  ) {
    return Row(
      children: [
        Expanded(flex: 3, child: Text(article)),
        Expanded(
          flex: 2,
          child: TextField(
            readOnly: true,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: IconButton(
                icon: const Icon(Icons.remove, size: 20),
                onPressed: () {
                  if (ligne.qty! > 1) {
                    setState(() {
                      ligne.qty = ligne.qty! - 1;
                      ligne.total =
                          ligne.qty! * ligne.priceSeller! -
                          ligne.montantRemise!;
                      sumTotal = calTotaux();
                    });
                  }
                },
              ),
              suffixIcon: IconButton(
                onPressed: () async {
                  var stockAt = await articleStockById(ligne.articleId!);
                  if (!ischeckStock && stockAt < ligne.qty! + 1) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Erreur quantité non disponible en stock",
                        ),
                      ),
                    );
                  } else {
                    setState(() {
                      ligne.qty = ligne.qty! + 1;
                      ligne.total =
                          ligne.qty! * ligne.priceSeller! -
                          ligne.montantRemise!;
                      sumTotal = calTotaux();
                    });
                  }
                },
                icon: const Icon(Icons.add, size: 20),
              ),
            ),
            onTap: () => showQty(context, ligne),
            textAlign: TextAlign.center,
            controller: qtyController,
          ),
        ),
        Expanded(
          child: TextField(
            readOnly: true,
            decoration: const InputDecoration(border: InputBorder.none),
            onTap: () => showReduction(context, ligne),
            controller: remiseController,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
        Expanded(child: Text(oCcy.format(price), textAlign: TextAlign.center)),
        Expanded(
          child: Text(
            oCcy.format(total),
            style: const TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          onPressed: () => function(),
          icon: const Icon(Icons.delete, color: Colors.red),
        ),
      ],
    );
  }

  void _addLigne(
    String artId,
    String arti,
    double priceBuy,
    double priceSeller,
    double stock,
    int isStock,
  ) async {
    if (!ischeckStock && stock <= 0 && isStock == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur quantité non disponible en stock"),
        ),
      );
    } else {
      LigneDocCu currentLigne = _lignes.firstWhere(
        (ligne) => ligne.articleId == artId,
        orElse: () => LigneDocCu(articleId: '', isStock: isStock),
      );
      if (currentLigne.articleId != "") {
        var stockAt = await articleStockById(currentLigne.articleId!);
        if (!ischeckStock && stockAt < currentLigne.qty! + 1 && isStock == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur quantité non disponible en stock"),
            ),
          );
        } else {
          setState(() {
            currentLigne.qty = currentLigne.qty! + 1;
            currentLigne.total =
                currentLigne.qty! * currentLigne.priceSeller! -
                currentLigne.montantRemise!;
            sumTotal = calTotaux();
          });
        }
      } else {
        final ligne = LigneDocCu(
          articleId: artId,
          article: arti,
          qty: 1,
          montantRemise: 0,
          priceBuy: priceBuy,
          priceSeller: priceSeller,
          total: priceSeller * 1,
          isStock: isStock,
        );
        setState(() {
          _lignes.insert(0, ligne);
          sumTotal = calTotaux();
        });
      }
      calMonais();
      FocusScope.of(context).requestFocus(searchFocus);
    }
  }

  //
  void restaurerDocument() async {
    var lign = await ligneDocumentById(documentId: docAttentCurrent['id']);
    setState(() {
      selectedAttent = -1;
      _lignes = lign;
      sumTotal = calTotaux();
    });
    FocusScope.of(context).requestFocus(searchFocus);
  }

  void deleteDocumentAttent() async {
    setState(() {
      selectedAttent = -1;
    });
    await documentDelete(docAttentCurrent['id']);
  }

  Widget _articleItem(
    String artId,
    String image,
    String title,
    double priceBuy,
    double priceSeller,
    double stock,
    int isStock,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: GestureDetector(
        onTap: () {
          _addLigne(artId, title, priceBuy, priceSeller, stock, isStock);
        },
        child: Center(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  height: MediaQuery.of(context).size.width / 17,
                  child: Image.file(
                    File(image),
                    fit: BoxFit.contain,

                    errorBuilder: (
                      BuildContext context,
                      Object exception,
                      StackTrace? stackTrace,
                    ) {
                      return Image.file(
                        File(logo),
                        fit: BoxFit.contain,
                        errorBuilder: (
                          BuildContext context,
                          Object exception,
                          StackTrace? stackTrace,
                        ) {
                          return const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          );
                        },
                      );
                    },
                  ),
                ),
                Center(
                  child: Text(
                    oCcy.format(priceSeller),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Text(
                    title,
                    softWrap: true,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: stock > 0 ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    stock > 0 ? 'Disponible $stock' : 'Rupture : $stock',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //
  void showAlertCustomer() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                color: Colors.white,
                height: MediaQuery.of(context).size.width / 2.5,
                width: MediaQuery.of(context).size.width / 2,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        onChanged: (value) async {
                          var client = await clientComptoirs(value);
                          setState(() {
                            clients = [];
                            clients = client;
                          });
                        },
                        decoration: const InputDecoration(
                          label: Text('Rechercher......'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const Divider(),
                      Center(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Code ')),
                              DataColumn(label: Text('Nom')),
                              DataColumn(label: Text('N° CC')),
                              DataColumn(label: Text('Mobile')),
                            ],
                            rows: List.generate(
                              clients.length,
                              (index) => DataRow(
                                selected: selectedIndex == index,
                                onSelectChanged: (value) {
                                  if (value != null && value) {
                                    setState(() {
                                      selectedIndex = index;
                                      client_id = clients[index]["id"];
                                      client = clients[index];
                                    });
                                  }
                                },
                                cells: [
                                  DataCell(Text('${clients[index]['code']}')),
                                  DataCell(
                                    Text('${clients[index]['denomination']}'),
                                  ),
                                  DataCell(
                                    Text('${clients[index]['nb_commerce']}'),
                                  ),
                                  DataCell(
                                    Text('${clients[index]['phone_mobil']}'),
                                  ),
                                ],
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
                Navigator.of(context).pop(context);
              },
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(context);
              },
              child: const Text('Valider'),
            ),
            TextButton(
              style: const ButtonStyle(
                backgroundColor: WidgetStatePropertyAll<Color>(Colors.green),
              ),
              onPressed: () {
                Navigator.of(context).pop(context);
                newCustomer();
              },
              child: const Text(
                'Nouveau client',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  //
  void showAttentDocument() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                color: Colors.white,
                height: MediaQuery.of(context).size.width / 2.5,
                width: MediaQuery.of(context).size.width / 2,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const Divider(),
                      Center(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Numéro')),
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('nb Article')),
                              DataColumn(label: Text('Montant')),
                            ],
                            rows: List.generate(
                              docAttentes.length,
                              (index) => DataRow(
                                selected: selectedAttent == index,
                                onSelectChanged: (value) {
                                  if (value != null && value) {
                                    setState(() {
                                      selectedAttent = index;
                                      docAttentCurrent = docAttentes[index];
                                    });
                                  }
                                },
                                cells: [
                                  DataCell(
                                    Text(
                                      '${docAttentes[index]['document_num']}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${docAttentes[index]['document_date']}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${docAttentes[index]['nombre_article']}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      oCcy.format(
                                        docAttentes[index]['montant_net'],
                                      ),
                                    ),
                                  ),
                                ],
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
            ElevatedButton.icon(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.red),
              ),
              onPressed: () {
                if (docAttentCurrent.isNotEmpty) {
                  deleteDocumentAttent();
                }
                Navigator.of(context).pop(context);
              },
              label: const Text('Supp', style: TextStyle(color: Colors.white)),
              icon: const Icon(Icons.delete, color: Colors.white),
            ),
            ElevatedButton.icon(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.green),
              ),
              onPressed: () {
                if (docAttentCurrent.isNotEmpty) {
                  restaurerDocument();
                }

                Navigator.of(context).pop(context);
              },
              label: const Text(
                'Valider',
                style: TextStyle(color: Colors.white),
              ),
              icon: const Icon(Icons.check, color: Colors.white),
            ),
          ],
        );
      },
    );
  }

  //new customer
  void newCustomer() async {
    TextEditingController denominationClient = TextEditingController();
    TextEditingController phoneClient = TextEditingController();
    TextEditingController emailClient = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nouveau client'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                padding: const EdgeInsets.all(10),
                color: Colors.white,
                height: MediaQuery.of(context).size.width / 4,
                width: MediaQuery.of(context).size.width / 3,
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        validator:
                            (value) =>
                                value!.isEmpty ? 'Nom obligatoire' : null,
                        controller: denominationClient,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Nom du client",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        validator:
                            (value) =>
                                value!.isEmpty ? 'Contact obligatoire' : null,
                        controller: phoneClient,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Contact du client",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: emailClient,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Email client (facultatif)",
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
                Navigator.pop(context, 'Annuler');
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  var cli = Client(
                    id: const Uuid().v4(),
                    code: await lastIdTable('clients', 'CLS'),
                    denomination: denominationClient.text,
                    phone_mobil_1: phoneClient.text,
                    address_mail: emailClient.text,
                    boutique_id: await getBoutiqueId(),
                    synchronise: 0,
                  );
                  client_id = cli.id!;
                  client = {'denomination': cli.denomination};
                  await constantInsert(cli, 'clients');
                  Navigator.pop(context, 'Valider');
                }
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }
}
