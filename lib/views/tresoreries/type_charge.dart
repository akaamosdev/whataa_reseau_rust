import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/mode_paiement.dart';
import 'package:whataa/models/type_charge.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class TypeChargePage extends StatefulWidget {
  const TypeChargePage({super.key});

  @override
  State<TypeChargePage> createState() => _TypeChargePageState();
}

class _TypeChargePageState extends State<TypeChargePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String, dynamic>> familles = [];
  String _id = '', famille = 'type_depenses';
  List<Map<String, dynamic>> fournisseurs = [
    {'id': '', 'denomination': 'Choisir'}
  ];

  bool edit = false;
  void defaultData() async {
    var ints = await lastId(famille);
    var fam = await typeAll();
    if (!edit) {
      setState(() {
        _code.text = ints.toString().padLeft(4, '0');
        edit = false;
      });
    } else {
      _name.text = "";
      _code.text = "";
    }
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

  void resetForm() async {
    var ints = await lastId(famille);
    setState(() {
      edit = false;
      _code.text = ints.toString().padLeft(4, '0');
      _name.text = "";
    });
  }

  void storeForm() async {
    var uuid = edit ? _id : Uuid().v4();
    var famil = TypeDepense(
        id: uuid,
        code: _code.text,
        name: _name.text,
        boutique_id: await getBoutiqueId(),
        synchronise: 0);
    int fami;
    if (!edit) {
      fami = await familleInsert(famil, famille);
    } else {
      fami = await familleUpdate(famil, famille);
    }
    if (fami != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Elément enregistré avec succès')));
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
          'Type de charge',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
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
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text('Code'))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text('Libelé'))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text('Action'))),
                  ],
                  rows: List<DataRow>.generate(
                    familles.length,
                    (index) => DataRow(cells: [
                      DataCell(Text('${familles[index]['code'] ?? ""}')),
                      DataCell(Text('${familles[index]['name'] ?? ""}')),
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
                          familles[index]['depense'] == null
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    confirmDelete(context, "type_depenses",
                                        familles[index]['id']);
                                  },
                                )
                              : SizedBox(),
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
          resetForm();
          _showForm(context);
        },
        child: Icon(Icons.add),
      ),
    );
  }

//confirm delete
  Future<void> confirmDelete(
      BuildContext context, String table, String id) async {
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
                onPressed: () {
                  tableDelete(table, id);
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
                            onFieldSubmitted: (value) {
                              storeForm();
                            },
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
              icon: Icon(Icons.close),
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
              icon: Icon(
                Icons.check,
                color: Colors.white,
              ),
              label: Text(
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
