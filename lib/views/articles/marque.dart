import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/message_constant.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/article/famille.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class MarquePage extends StatefulWidget {
  const MarquePage({super.key});

  @override
  State<MarquePage> createState() => _MarquePageState();
}

class _MarquePageState extends State<MarquePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String, dynamic>> familles = [];
  String _id = '', famille = 'marques';

  bool edit = false;
  void defaultData() async {
    var ints = await lastId(famille);
    var fam = await getParams(famille);
    if (!edit) {
      setState(() {
        _name.text = '';
        _code.text = 'M${ints.toString().padLeft(4, '0')}';
        edit = false;
      });
    } else {}
    familles = [];
    setState(() {
      familles = fam;
    });
  }

  void editForm(dynamic fam) async {
    setState(() {
      edit = true;
      _id = fam['id'];
      _code.text = fam['code'];
      _name.text = fam['name'];
    });
    _showForm(context);
  }

  void storeForm() async {
    var uuid = edit ? _id : Uuid().v4();
    var famil =
        Famille(id: uuid,compagny_id:  await getCompagnyId(), code: _code.text, name: _name.text, synchronise: 0);
    ApiResponse fami=ApiResponse();
    if (!edit) {
      fami = await insertDataParam(famil, famille);
    } else {
      fami = await updateDataParam(famil, famille);
    }
    if (fami.data != null) {
      msgScafold(context, fami.data.toString());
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
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 5,
        title: const Text(
          'Liste des marques',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          //IconButton(onPressed: () {}, icon: Icon(Icons.add_circle_outline))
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
                              if (familles[index]['artId'] == null) {
                                confirmeTable(context, "marques",
                                    familles[index]['id'], defaultData);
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
          title: const Text(
            'Formulaire',
            style: TextStyle(fontSize: 14),
          ),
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
                                label: Text('Nom de marque'),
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
