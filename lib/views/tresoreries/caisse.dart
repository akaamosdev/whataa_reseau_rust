import 'package:flutter/services.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/caisse.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:whataa/models/reglement.dart';

class CaissePage extends StatefulWidget {
  const CaissePage({super.key});

  @override
  State<CaissePage> createState() => _CaissePageState();
}

class _CaissePageState extends State<CaissePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
 
  List<Map<String, dynamic>> familles = [];
  String _id = '', famille = 'caisses';
  int type_mvt =0;
  List<Map<String, dynamic>> caisses = [
      {'id': '', 'name': 'Choisir'}
    ];

  final oCcy = NumberFormat("#,###.##", "fr");

  bool edit = false;
  void defaultData() async {
    var ints = await lastId(famille);
    var fam = await caisseAll();
    if (!edit) {
      setState(() {
        _name.text = '';
        _code.text = ints.toString().padLeft(4, '0');
        edit = false;
      });
    } else {}
    familles = [];
    setState(() {
      familles = fam;
    });
  }

  void editForm(String id) async {
    var fam = await familleById(famille, id);
    setState(() {
      edit = true;
      _id = id;
      _code.text = fam['code'];
      _name.text = fam['name'];
    });
    _showForm(context);
  }

  void storeForm() async {
    var uuid = edit ? _id : const Uuid().v4();
    var famil = Caisse(
        id: uuid,
        code: _code.text,
        name: _name.text,
        boutique_id: await getBoutiqueId(),
        statut: 0,
        synchronise: 0);
    int fami;
    if (!edit) {
      fami = await familleInsert(famil, famille);
    } else {
      fami = await familleUpdate(famil, famille);
    }
    if (fami != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Elément enregistré avec succès')));
      defaultData();
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Erreur inattendu')));
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    defaultData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 5,
        title: const Text(
          'Caisse de boutique',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          ElevatedButton.icon(onPressed: (){
            addMvtCaisse(context);
          }, label: Text('Mouvement caisse'),icon: Icon(Icons.add),)
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  columns: [
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 6,
                            child: const Text('Code'))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 6,
                            child: const Text('Libellé '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 6,
                            child: const Text('Solde '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 6,
                            child: const Text('Statut '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 6,
                            child: const Text('Action '))),
                  ],
                  rows: List<DataRow>.generate(
                    familles.length,
                    (index) => DataRow(cells: [
                      DataCell(Text('${familles[index]['code'] ?? ""}')),
                      DataCell(Text('${familles[index]['name'] ?? ""}')),
                      DataCell(
                          Text(oCcy.format(familles[index]['solde'].abs()))),
                      DataCell(
                          Text(familles[index]['solde']>0?'Crediteur':'Débiteur')),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.black,
                            ),
                            onPressed: () {
                              editForm(familles[index]['id']);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              delete(context, familles[index]['id']);
                            },
                          ),
                        ],
                      )),
                    ]),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showForm(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }


  Future<void> delete(BuildContext context, String id) async {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Confirmation"),
            content:
                const Text("Voulez vous vraiement supprimer cet élément !"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, 'Fermer');
                },
                child: const Text('Non'),
              ),
              TextButton(
                onPressed: () async {
                  bool statut = await caisseDelete(id);
                  if (!statut) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            'Désolé vous ne pouvez supprimer cet élément')));
                  }
                  defaultData();
                  Navigator.of(context).pop("Oui");
                },
                child: const Text('Oui'),
              ),
            ],
          );
        });
  }

  //show form
  Future<void> _showForm(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Formulaire'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 10,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: _code,
                            decoration: const InputDecoration(
                                hintText: '',
                                label: Text('Code'),
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                                hintText: '',
                                label: Text('Nom du compte'),
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ),
                    ],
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
        );
      },
      barrierDismissible: false,
    );
  }

  Future<void> addMvtCaisse(BuildContext context) async {
  TextEditingController comment = TextEditingController();
  TextEditingController montant = TextEditingController();
  List<Map<String, dynamic>> caises = [
      {'id': '', 'name': 'Choisir'}
    ];
  var caiss = await getAlls("caisses");
  String caisseId = "";
  caises.addAll(caiss);
void storeMvtCaisse()async{
  double mtn=double.parse(montant.text);
  var regle=Reglement(
    id: Uuid().v4(),
     user_id: await getUserId(),
   document_id: '0',
    boutique_id: await getBoutiqueId(),
   caisse_id: caisseId,
    reglement_num: DateTime.now().toString(), 
   reglement_date: DateFormat("yyyy-mm-dd").format(DateTime.now()),
    montant: type_mvt==2?mtn :-1*mtn, 
    mode_paiement_id: "0", synchronise: 0);
    await reglementInsert(regle);
    Navigator.pop(context, 'valider');
    defaultData();
}

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Mouvement de caisse'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 5,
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
                              value: type_mvt,
                              onChanged: (int? newValue) async {
                                setState(() {
                                  type_mvt = newValue!;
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
                                  child: Text("Débit"),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text("Crédit"),
                                ),
                              ]),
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
                            items: caises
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
                  )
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
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  storeMvtCaisse();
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
