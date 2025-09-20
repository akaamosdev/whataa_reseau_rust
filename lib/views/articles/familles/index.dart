import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/article/famille.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class FamilleIndexPage extends StatefulWidget {
  const FamilleIndexPage({super.key});

  @override
  State<FamilleIndexPage> createState() => _FamilleIndexPageState();
}

class _FamilleIndexPageState extends State<FamilleIndexPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String, dynamic>> familles = [];
  String _id = '', famille = 'familles';

  bool edit = false;
  void defaultData() async {
    var ints = await lastId(famille);
    var fam = await famillePaginate();
    if (!edit) {
      setState(() {
        _name.text = '';
        _code.text = 'FA${ints.toString().padLeft(4, '0')}';
        edit = false;
      });
    } else {}
    familles = [{}];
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
    var uuid = edit ? _id : Uuid().v4();
    var famil =
        Famille(id: uuid,compagny_id:await getCompagnyId(), code: _code.text, name: _name.text, synchronise: 0);
    int fami;
    if (!edit) {
      fami = await familleInsert(famil, famille);
    } else {
      fami = await familleUpdate(famil, famille);
    }
    if (fami != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Elément enregistré avec succès')));
      setState(() {
        _code.text = _name.text = "";
        edit = false;
      });
      defaultData();
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur inattendu')));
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
          'Familles d\'articles',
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
                            child: Text('Libellé '))),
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
                            icon: Icon(
                              Icons.edit,
                              color: Colors.black,
                            ),
                            onPressed: () {
                              editForm(familles[index]['id']);
                            },
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              if (familles[index]['sousfamille'] == null) {
                                confirmeTable(context, "familles",
                                    familles[index]['id'], defaultData);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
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
        child: Icon(Icons.add),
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
                                label: Text('Nom de Famille'),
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
