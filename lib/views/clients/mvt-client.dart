import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/ecritureComptable.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/views/clients/index.dart';
import 'package:whataa/views/reglements/recu_client.dart';
import 'package:whataa/views/ventes/reglements/recu-pdf.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/client_controller.dart';
import '../../controllers/document_controller.dart';
import '../../controllers/user_controller.dart';

class MvtClientIndex extends StatefulWidget {
  const MvtClientIndex({super.key});

  @override
  State<MvtClientIndex> createState() => _MvtClientIndexState();
}

class _MvtClientIndexState extends State<MvtClientIndex> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> reglements;
  int pageNumber = 1;
  int pageSize = 25, dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;

    setState(() {
      reglements = mvtClientAll(ofset);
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
                              tooltip: "Retour",
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => const ClientPage()));
                              },
                              icon: const Icon(Icons.arrow_back)),
                          const Text(
                            'Retrait/versement client',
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
                        reglements = reglementClientSearch(value);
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
                  future: reglements,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("Error : ${snapshot.error}");
                    } else {
                      dataLenght = snapshot.data!.length;
                      return DataTable(
                        columnSpacing: 50,
                        columns: const [
                          DataColumn(label: Text('Numéro')),
                          DataColumn(label: Text('Date ')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Client')),
                          DataColumn(label: Text('Caisse')),
                          DataColumn(label: Text('Paiement')),
                          DataColumn(label: Text('Montant')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: snapshot.data!
                            .map((reglement) => DataRow(cells: [
                                  DataCell(
                                      Text('${reglement['reglement_num']}')),
                                  DataCell(
                                      Text('${reglement['reglement_date']}')),
                                  DataCell(Text(
                                      double.parse(reglement['montant'].toString()).isNegative ? 'Rétrait' : 'Versement')),
                                  DataCell(Text('${reglement['client']}')),
                                  DataCell(Text('${reglement['caisse']}')),
                                  DataCell(
                                      Text('${reglement['modePay'] ?? ""}')),
                                  DataCell(Text(
                                      oCcy.format(reglement['montant'] ?? 0))),
                                  DataCell(Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.visibility,
                                          color: Colors.black,
                                        ),
                                        onPressed: () {
                                          if (! double.parse(reglement['montant'].toString()).isNegative) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      RecuClientPage(
                                                        reglementId:
                                                            reglement['id'],
                                                      )));
                                          }
                                        },
                                      ),
                                      reglement['comptabilise'] == null
                                          ? Row(
                                              children: [
                                                IconButton(
                                                  tooltip: "Modifier",
                                                  icon: const Icon(
                                                    Icons.edit,
                                                    color: Colors.black,
                                                  ),
                                                  onPressed: () {
                                                    showFormMvt(
                                                        context, reglement);
                                                  },
                                                ),
                                                IconButton(
                                                  tooltip: "Supprimer",
                                                  icon: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                  ),
                                                  onPressed: () {
                                                    confirmeDelete(
                                                        reglement['id']);
                                                  },
                                                ),
                                              ],
                                            )
                                          : const SizedBox(),
                                    ],
                                  )),
                                ]))
                            .toList(),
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
          showFormMvt(context, {});
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> confirmeDelete(String id) async {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Alert"),
            content: const Text("Voulez vous supprimer cet élément"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, 'Non');
                },
                child: const Text('Non'),
              ),
              TextButton(
                onPressed: () {
                  tableDelete("reglements", id);
                  Navigator.pop(context, 'Oui');
                },
                child: const Text('Oui'),
              ),
            ],
          );
        });
  }

  //show form
  Future<void> showFormMvt(
      BuildContext context, Map<String, dynamic> regle) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TextEditingController dateMvt = TextEditingController();
    TextEditingController montant = TextEditingController();
    TextEditingController refPiece = TextEditingController();
    TextEditingController comment = TextEditingController();
    String dateMvtEng = "", caisseId = "", clientId = "", modeId = "";
    int typeMvt = 0;
    List<Map<String, dynamic>> caisses = [
      {'id': '', 'name': 'Choisir'}
    ];
    List<Map<String, dynamic>> modes = [
      {'id': '', 'name': 'Choisir'}
    ];
    List<Map<String, dynamic>> clients = [
      {'id': '', 'denomination': 'Choisir'}
    ];
    var caiss = await getAlls("caisses");
    var client = await getAlls("Clients");
    var modAll = await getAlls("mode_paiements");
    caisses.addAll(caiss);
    clients.addAll(client);
    modes.addAll(modAll);
    if (regle.isNotEmpty) {
      typeMvt = double.parse(regle['montant'].toString()).isNegative ? 2 : 1;
      dateMvtEng = regle['reglement_date'];
      dateMvt.text = DateFormat("dd/MM/yyyy")
          .format(DateTime.parse(regle['reglement_date']));
      clientId = regle['client_id'];
      caisseId = regle['caisse_id'];
      modeId = regle['mode_paiement_id'];
      montant.text = (regle['montant'].abs().toInt()).toString();
      refPiece.text = regle['reference'] ?? '';
      comment.text = regle['comment'] ?? '';
    }
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Retrait/versement client'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 2.5,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: DropdownButtonFormField<int>(
                              decoration: const InputDecoration(
                                  label: Text("Type de mouvement"),
                                  border: OutlineInputBorder()),
                              value: typeMvt,
                              onChanged: (int? newValue) async {
                                setState(() {
                                  typeMvt = newValue!;
                                });
                              },
                              validator: (value) =>
                                  (value == 0) ? 'Champ obligatoire ' : null,
                              items: const [
                                DropdownMenuItem(
                                  value: 0,
                                  child: Text("Choisir..."),
                                ),
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text("Versement"),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text("Retrait"),
                                ),
                              ]),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: TextFormField(
                            style: const TextStyle(height: 1),
                            validator: (value) =>
                                (value! == '') ? 'Champ obligatoire ' : null,
                            decoration: InputDecoration(
                              labelText: 'Date',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  var result = await selectDate(context);
                                  if (result.isNotEmpty) {
                                    setState(() {
                                      dateMvt.text = result[1];
                                      dateMvtEng = result[0];
                                    });
                                  }
                                },
                              ),
                              border: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.green),
                              ),
                            ),
                            readOnly: true,
                            controller: dateMvt,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                                label: Text("Choisir un client"),
                                border: OutlineInputBorder()),
                            value: clientId,
                            onChanged: (String? newValue) async {
                              setState(() {
                                clientId = newValue!;
                              });
                            },
                            validator: (value) =>
                                (value == "") ? 'Champ obligatoire ' : null,
                            items: clients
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
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                                label: Text("Choisir un compte"),
                                border: OutlineInputBorder()),
                            value: caisseId,
                            onChanged: (String? newValue) async {
                              setState(() {
                                caisseId = newValue!;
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
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                                label: Text("Choisir mode paiement"),
                                border: OutlineInputBorder()),
                            value: modeId,
                            onChanged: (String? newValue) async {
                              setState(() {
                                modeId = newValue!;
                              });
                            },
                            validator: (value) =>
                                (value == "") ? 'Champ obligatoire ' : null,
                            items: modes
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
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: TextFormField(
                            controller: montant,
                            validator: (value) =>
                                (value == "") ? 'Champ obligatoire ' : null,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                                hintText: '',
                                label: Text('Montant'),
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: TextFormField(
                        controller: refPiece,
                        decoration: const InputDecoration(
                            hintText: '',
                            label: Text('Référence pièce '),
                            border: OutlineInputBorder()),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: TextFormField(
                        controller: comment,
                        decoration: const InputDecoration(
                            hintText: '',
                            label: Text('Commentaire'),
                            border: OutlineInputBorder()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
              style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.green)),
              onPressed: () async {
                if (formKey.currentState!.validate() && typeMvt != 0) {
                  var reg = Reglement(
                      id: regle.isEmpty ? const Uuid().v4() : regle['id'],
                      user_id: await userCurrentId(),
                      document_id: "",
                      boutique_id: await getBoutiqueId(),
                      caisse_id: caisseId,
                      reglement_num:
                          await lastIdReglement('MVT', clientId: "!="),
                      reglement_date: dateMvtEng,
                      montant:
                          (typeMvt == 2 ? -1 : 1) * double.parse(montant.text),
                      fournisseur_id: "",
                      client_id: clientId,
                      mode_paiement_id: modeId,
                      commentaire: comment.text,
                      reference: refPiece.text,synchronise: 0);
                  //

                  if (regle.isEmpty) {
                    await reglementInsert(reg);
                  } else {
                    await reglementUpdate(reg);
                  }
                  //adjust all invoice with payment
                  if (typeMvt == 1) {
                    var docNoPayment = await documentImpayerByClient(clientId);
                    double montantReg = double.parse(montant.text);
                    for (var doc in docNoPayment) {
                      await regleWithVersementById(
                          reg.id, doc['docId'], montantReg, doc['reste']);
                      montantReg = await getVersementNoUserById(reg.id!);
                      if (montantReg == 0) {
                        break;
                      }
                    }
                  }

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Opération effectué avec succès')));
                  Navigator.of(context).pop();
                  loadData();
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
        );
      },
      barrierDismissible: false,
    );
  }
}
