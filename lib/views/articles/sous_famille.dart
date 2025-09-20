import 'dart:ffi';

import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/articles/sous_famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/article/sous_famille.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class SousFamilleIndexPage extends StatefulWidget {
  const SousFamilleIndexPage({super.key});

  @override
  State<SousFamilleIndexPage> createState() => _SousFamilleIndexPageState();
}

class _SousFamilleIndexPageState extends State<SousFamilleIndexPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String, dynamic>> sous_familles = [];
  String _id = '', sous_famille = 'sous_familles', familleId = "";
  late List<Map<String, dynamic>> familles = [
    {'': 'Choisir'}
  ];
  bool edit = false;
  void _getData() async {
    var famil = await familleAll('familles');
    setState(() {
      familles.addAll(famil);
    });
  }

  void defaultData() async {
    var ints = await lastId(sous_famille);
    var fam = await sousFamilles();
    sous_familles = [];
    setState(() {
      sous_familles.addAll(fam);
      _name.text = '';
      _code.text = 'SF${ints.toString().padLeft(4, '0')}';
      edit = false;
      familleId = "";
    });
  }

  void editForm(String id) async {
    var fam = await familleById(sous_famille, id);
    setState(() {
      edit = true;
      _id = id;
      _code.text = fam['code'];
      _name.text = fam['name'];
      familleId = fam['famille_id'];
    });
    _showForm(context);
  }

  void storeForm() async {
    var uuid = edit ? _id : Uuid().v4();
    var famil = SousFamille(
        id: uuid,
        code: _code.text,
        name: _name.text,
        familleId: familleId,
        synchronise: 0);
    int fami;
    if (!edit) {
      fami = await familleInsert(famil, sous_famille);
    } else {
      fami = await familleUpdate(famil, sous_famille);
    }
    if (fami != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Elément enregistré avec succès')));
      defaultData();
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur inattendu')));
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    defaultData();
    _getData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 5,
        title: const Text(
          'Liste des sous familles d\'articles',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.add_circle_outline))
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (sous_familles.isNotEmpty)
                    DataTable(
                      columns: [
                        DataColumn(
                            label: SizedBox(
                                width: MediaQuery.of(context).size.width / 4,
                                child: Text('Code'))),
                        DataColumn(
                            label: SizedBox(
                                width: MediaQuery.of(context).size.width / 4,
                                child: Text('Sous famille '))),
                        DataColumn(
                            label: SizedBox(
                                width: MediaQuery.of(context).size.width / 4,
                                child: Text('Famille '))),
                        DataColumn(
                            label: SizedBox(
                                width: MediaQuery.of(context).size.width / 4,
                                child: Text('Action'))),
                      ],
                      rows: List<DataRow>.generate(
                        sous_familles.length,
                        (index) => DataRow(cells: [
                          DataCell(
                              Text('${sous_familles[index]['code'] ?? ""}')),
                          DataCell(
                              Text('${sous_familles[index]['name'] ?? ""}')),
                          DataCell(
                              Text('${sous_familles[index]['famille'] ?? ""}')),
                          DataCell(Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.black,
                                ),
                                onPressed: () {
                                  editForm(sous_familles[index]['id']);
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  if (sous_familles[index]['artId'] == null) {
                                    confirmeTable(
                                        context,
                                        "sous_familles",
                                        sous_familles[index]['id'],
                                        defaultData);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Désolé ne pouvez pas supprimer cet élément.')));
                                  }
                                },
                              ),
                            ],
                          )),
                        ]),
                      ),
                    )
                  else
                    const Center(
                      child: Text('Aucun élément'),
                    ),
                ],
              )),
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
          title: const Text('Sous famille'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 3,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: _code,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Code'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Nom sous Famille'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: DropdownButtonFormField<String>(
                      decoration: inputDecoDrop('Familles'),
                      value: familleId,
                      onChanged: (String? newValue) {
                        setState(() {
                          familleId = newValue!;
                        });
                      },
                      validator: (value) =>
                          (value! == 0) ? 'Champ obligatoire ' : null,
                      items: familles.map((Map<String, dynamic> entry) {
                        return DropdownMenuItem<String>(
                          value: entry['id'] ?? "",
                          child: Text(entry['name'] ?? ""),
                        );
                      }).toList(),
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
