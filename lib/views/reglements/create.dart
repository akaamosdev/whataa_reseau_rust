import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/fournisseur_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ecritureComptable.dart';
import 'package:whataa/models/fournisseur.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/models/reglement_documents.dart';
import 'package:whataa/views/reglements/index.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/article_controller.dart';

class ReglementCreatePage extends StatefulWidget {
  String reglementId;
  ReglementCreatePage({super.key, required this.reglementId});

  @override
  State<ReglementCreatePage> createState() => _ReglementCreatePageState();
}

class _ReglementCreatePageState extends State<ReglementCreatePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController code = TextEditingController();
  TextEditingController document_num = TextEditingController();
  TextEditingController reference = TextEditingController();
  TextEditingController comment = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController dateCreation = TextEditingController();
  String date_english_creat = "";
  String fournisseur_id = "",
      caisse_id = "",
      mode_paiement_id = "",
      documentId = "";
  List<Map<String, dynamic>> fournisseurs = [
    {'id': '', 'denomination': 'Choisir'}
  ];
  List<Map<String, dynamic>> caisses = [
    {'id': '', 'name': 'Choisir'}
  ];
  List<Map<String, dynamic>> modePaiments = [
    {'id': '', 'name': 'Choisir'}
  ];
  double montantMax = 0;
  int selectedInde = -1;
  final oCcy = NumberFormat("#,###.##", "fr");
  List<Map<String, dynamic>> documents = [];
  //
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
      date_english_creat =
          '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-' '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
      dateCreation.text =
          '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
    });
  }

  void storeForm() async {
    if (widget.reglementId.isNotEmpty) {
      await constantDelete("reglements", widget.reglementId);
      await regleDocDelete(widget.reglementId);
      var mont = await documentById(documentId: documentId);
      setState(() {
        montantMax =
            mont['reste'] != null ? double.parse(mont['reste'].toString()) : 0;
      });
    }
    if (double.parse(montant.text) <= montantMax.roundToDouble()) {
      var reg = Reglement(
          id: Uuid().v4(),
          user_id: await userCurrentId(),
          boutique_id: await getBoutiqueId(),
          document_id: documentId,
          caisse_id: caisse_id,
          reglement_num: code.text,
          reglement_date: date_english_creat,
          montant: double.parse(montant.text),
          fournisseur_id: fournisseur_id,
          mode_paiement_id: mode_paiement_id,
          synchronise: 0);
      await reglementInsert(reg);
      //insertEcritureFournClient(reg);
      var regleDoc = ReglementDocument(
        id: const Uuid().v4(),
        reglement_id: reg.id,
        document_id: documentId,
        synchronise: 0,
        montant: double.parse(montant.text),
      );
      await constantInsert(regleDoc, 'reglement_documents');

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Réglément éffectué avec succès")));
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ReglementIndexPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Montant saisir est superieur à la facture")));
    }
  }

  void _loadData() async {
    var fours = await fournisseurAll();
    var caiss = await familleAll("caisses");
    var modes = await familleAll("mode_paiements");
    setState(() {
      fournisseurs.addAll(fours);
      caisses.addAll(caiss);
      modePaiments.addAll(modes);
    });
    if (widget.reglementId != "") {
      editForm();
    } else {
      var cod = await lastIdTable('reglements', 'REG');

      setState(() {
        code.text = cod;
      });
    }
  }

  void editForm() async {
    var regle = await constantById('reglements', widget.reglementId);
    var mont = await documentById(documentId: regle['document_id']);
    setState(() {
      code.text = regle['reglement_num'] ?? "";
      fournisseur_id = regle['fournisseur_id'] ?? "";
      documentId = regle['document_id'] ?? "";
      dateCreation.text = regle['reglement_date'] ?? "";
      date_english_creat = regle['reglement_date'] ?? "";
      caisse_id = regle['caisse_id'] ?? "";
      mode_paiement_id = regle['mode_paiement_id'] ?? "";
      reference.text = regle['reference'] ?? "";
      comment.text = regle['commentaire'] ?? "";
      montant.text = regle['montant'].toString();
      document_num.text = mont['document_num'] ?? "";
      montantMax = double.tryParse(mont['reste'].toString())!;
    });
  }

  void choiseInvoice(Map<String, dynamic> document) async {}
  @override
  void initState() {
    _loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage("assets/images/bg-naturel-03.jpg"),
              fit: BoxFit.cover,
              opacity: 1),
        ),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.width / 2.2,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(10)),
            child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    icon: Icon(Icons.arrow_back)),
                                Text('Réglement'),
                              ],
                            )
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: montantMax != 0
                              ? Text(
                                  "Montant a payé : ${oCcy.format(montantMax)}",
                                  style: TextStyle(color: Colors.red),
                                )
                              : SizedBox(),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        textField(code, 'Code', 1),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                  label: Text("Fournisseurs"),
                                  border: OutlineInputBorder()),
                              value: fournisseur_id,
                              onChanged: (String? newValue) async {
                                var art = await documentByFournis(
                                    fournisseurId: newValue!);
                                if (art.isNotEmpty) {
                                  showAlertCustomer();
                                  setState(() {
                                    selectedInde = -1;
                                    documents = [];
                                    documents.addAll(art);
                                  });
                                }
                                setState(() {
                                  fournisseur_id = newValue;
                                });
                              },
                              validator: (value) =>
                                  (value == "") ? 'Champ obligatoire ' : null,
                              items: fournisseurs
                                  .map<DropdownMenuItem<String>>(
                                    (Map<String, dynamic> item) =>
                                        DropdownMenuItem<String>(
                                      value: item['id'].toString(),
                                      child: Text('${item['denomination']}'),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        textField(document_num, 'N° Facture ', 1,
                            required: false),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: TextFormField(
                              style: TextStyle(height: 1),
                              validator: (value) =>
                                  (value! == '') ? 'Champ obligatoire ' : null,
                              decoration: InputDecoration(
                                labelText: 'Date',
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.calendar_today),
                                  onPressed: () {
                                    _selectDateCreat();
                                  },
                                ),
                                border: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.green),
                                ),
                              ),
                              readOnly: true,
                              controller: dateCreation,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                  label: Text("Caisse"),
                                  border: OutlineInputBorder()),
                              value: caisse_id,
                              onChanged: (String? newValue) async {
                                setState(() {
                                  caisse_id = newValue!;
                                });
                              },
                              validator: (value) =>
                                  (value == "") ? 'Champ obligatoire ' : null,
                              items: caisses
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
                        ),
                        textField(
                          montant,
                          'Montant payé',
                          1,
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                  label: Text("Mode de paiement"),
                                  border: OutlineInputBorder()),
                              value: mode_paiement_id,
                              onChanged: (String? newValue) async {
                                setState(() {
                                  mode_paiement_id = newValue!;
                                });
                              },
                              validator: (value) =>
                                  (value == "") ? 'Champ obligatoire ' : null,
                              items: modePaiments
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
                        ),
                        textField(reference, 'Référence pièce ', 1,
                            required: false)
                      ],
                    ),
                    Row(
                      children: [
                        textField(comment, "Commentaire", 1, required: false)
                      ],
                    ),
                    Divider(),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushNamed('/achats');
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Fermer'),
                          ),
                          ElevatedButton.icon(
                            style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.all(Colors.green)),
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                storeForm();
                              }
                            },
                            icon: const Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Valider',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                )),
          ),
        ),
      ),
    );
  }

  Widget textField(TextEditingController controller, String name, int flex,
      {TextInputType type = TextInputType.name,
      bool required = true,
      bool isDisabled = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          style: TextStyle(height: 1),
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          validator: (value) =>
              (value!.isEmpty && required) ? 'Ce champs est obligatore' : null,
          decoration: InputDecoration(
              hintText: '',
              label: Text(name),
              border: OutlineInputBorder()),
        ),
      ),
    );
  }

  void showAlertCustomer() async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: StatefulBuilder(builder: (context, setState) {
              return Container(
                color: Colors.white,
                height: MediaQuery.of(context).size.width / 2.5,
                width: MediaQuery.of(context).size.width / 2,
                child: SingleChildScrollView(
                  child: Column(children: [
                    TextFormField(
                      onChanged: (value) async {
                        var art = await documentByFournis(fournisseurId: value);
                        setState(() {
                          documents = [];
                          documents = art;
                        });
                      },
                      decoration: const InputDecoration(
                        label: Text('Rechercher......'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    Divider(),
                    Center(
                        child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: DataTable(
                        columnSpacing: 50,
                        columns: const [
                          DataColumn(label: Text('Date ')),
                          DataColumn(label: Text('N° Facture')),
                          DataColumn(label: Text('Montant')),
                          DataColumn(label: Text('Règlé')),
                          DataColumn(label: Text('Reste')),
                        ],
                        rows: List.generate(
                            documents.length,
                            (index) => DataRow(
                                    selected: selectedInde == index,
                                    onSelectChanged: (value) {
                                      if (value != null && value) {
                                        setState(
                                          () {
                                            selectedInde = index;
                                            checkDocument(index);
                                          },
                                        );
                                      }
                                    },
                                    cells: [
                                      DataCell(Text(
                                          '${documents[index]['document_date']}')),
                                      DataCell(Text(
                                          '${documents[index]['document_num']}')),
                                      DataCell(Text(
                                          oCcy.format(documents[index]['montant_net']))),
                                      DataCell(Text(
                                          '${documents[index]['paye'] != null ? oCcy.format(documents[index]['paye']) : 0}')),
                                      DataCell(Text(
                                          '${documents[index]['reste'] != null ? oCcy.format(documents[index]['reste']) : 0}')),
                                    ])),
                      ),
                    )),
                  ]),
                ),
              );
            }),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(context);
                  },
                  child: Text('Fermer')),
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(context);
                  },
                  child: Text('Valider')),
            ],
          );
        });
  }

  void checkDocument(int index) {
    setState(() {
      montantMax = documents[index]["reste"] != null
          ? double.tryParse(documents[index]["reste"].toString())!
          : double.tryParse(documents[index]["montant_net"].toString())!;
      documentId = documents[index]["id"];
      document_num.text = documents[index]["document_num"];
    });
  }
}
