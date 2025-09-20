import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/depot.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class DepotPage extends StatefulWidget {
  const DepotPage({super.key});

  @override
  State<DepotPage> createState() => _DepotPageState();
}

class _DepotPageState extends State<DepotPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String, dynamic>> depots = [];
  String _id = '', famille = 'depots';

  bool edit = false;
  void defaultData() async {
    var ints = await lastId(famille);
    var fam = await depotAll();
    if (!edit) {
      setState(() {
        _name.text = '';
        _code.text = 'D${ints.toString().padLeft(4, '0')}';
        edit = false;
      });
    } else {}
    depots = [];
    setState(() {
      depots = fam;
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
    var famil = Depot(
        id: uuid,
        boutique_id: await getBoutiqueId(),
        code: _code.text,
        name: _name.text,
        defaut: 0,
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
    defaultData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 5,
        title: const Text(
          'Dépôt de stockage',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add_circle_outline))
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
                            width: MediaQuery.of(context).size.width / 4,
                            child: const Text('Code'))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 4,
                            child: const Text('Libellé '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 4,
                            child: const Text('Défaut '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 4,
                            child: const Text('Action'))),
                  ],
                  rows: List<DataRow>.generate(
                    depots.length,
                    (index) => DataRow(cells: [
                      DataCell(Text('${depots[index]['code'] ?? ""}')),
                      DataCell(Text('${depots[index]['name'] ?? ""}')),
                      DataCell(Checkbox(
                        value: depots[index]['defaut'] == 1,
                        onChanged: (value) {
                          chooseDefaut(
                              {'defaut': 1}, 'depots', depots[index]['id']);
                          defaultData();
                        },
                      )),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.black,
                            ),
                            onPressed: () {
                              editForm(depots[index]['id']);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              if (depots[index]['artId'] == null) {
                                confirmeTable(context, "unites",
                                    depots[index]['id'], defaultData);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    content: Text(
                                        'Désolé ne pouvez pas supprimer cet élément.')));
                              }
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
                                label: Text('Nom du dépôt'),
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
}
