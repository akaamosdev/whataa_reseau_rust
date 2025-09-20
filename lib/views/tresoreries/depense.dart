import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/depense.dart';
import 'package:whataa/models/ecritureComptable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class DepenseIndexPage extends StatefulWidget {
  const DepenseIndexPage({super.key});

  @override
  State<DepenseIndexPage> createState() => _DepenseIndexPageState();
}

class _DepenseIndexPageState extends State<DepenseIndexPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  TextEditingController dateDepense = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController refPiece = TextEditingController();
  TextEditingController comment = TextEditingController();
  late Future<List<Map<String, dynamic>>> depenses = depenseAll(0);
  String _id = '', famille = 'depenses';
  String type_depense_id = "", caisse_id = "", mode_paiement_id = "";
  String table = "clients", _date_english_creat = "";
  List<Map<String, dynamic>> typeDepenses = [
    {'id': '', 'name': 'Choisir'}
  ];
  List<Map<String, dynamic>> mode_paiements = [
    {'id': '', 'name': 'Choisir'}
  ];
  List<Map<String, dynamic>> caisses = [
    {'id': '', 'name': 'Choisir'}
  ];
  final oCcy = NumberFormat("#,###.##", "fr");
  int pageNumber = 1;
  int pageSize = 25, dataLenght = 0;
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
      _date_english_creat =
          '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-' '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
      dateDepense.text =
          '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
    });
  }

  bool edit = false;
  void defaultData() async {
    getDateCreation(selectedDate);
    var modes = await getAlls("mode_paiements");
    var types = await getAlls("type_depenses");
    var caiss = await getAlls("caisses");
    var ints = await lastId(famille);
    int ofset = (pageNumber - 1) * pageSize;
    if (!edit) {
      setState(() {
        _code.text = ints.toString().padLeft(4, '0');
        edit = false;
      });
    } else {}
    setState(() {
      depenses = depenseAll(ofset);
      caisses.addAll(caiss);
      mode_paiements.addAll(modes);
      typeDepenses.addAll(types);
      type_depense_id = types[0]['id'];
      caisse_id = caiss[0]['id'];
      mode_paiement_id = modes[0]['id'];
    });
  }

  void editForm(String id) async {
    var fam = await familleById(famille, id);

    setState(() {
      edit = true;
      _id = id;
      _code.text = fam['code'];
      dateDepense.text = fam['date_depense'];
      type_depense_id = fam['type_depense_id'];
      caisse_id = fam['caisse_id'];
      montant.text = fam['montant'];
      mode_paiement_id = fam['mode_paiement_id'];
    });
    _showForm(context);
  }

  void storeForm() async {
    var uuid = edit ? _id : Uuid().v4();
    var famil = Depense(
        id: uuid,
        code: _code.text,
        date_depense: _date_english_creat,
        type_depense_id: type_depense_id,
        user_id: 1,
        caisse_id: caisse_id,
        montant: montant.text,
        comment: comment.text,
        ref_piece: refPiece.text,
        synchronise: 0,
        mode_paiement_id: mode_paiement_id);
    int fami;
    if (!edit) {
      fami = await familleInsert(famil, famille);
    } else {
      edit = true;
      fami = await familleUpdate(famil, famille);
    }
    if (fami != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Elément enregistré avec succès')));
      resetForm();
      defaultData();
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur inattendu')));
    }
  }

  void resetForm() {
    _code.text = dateDepense.text = type_depense_id = caisse_id =
        montant.text = comment.text = refPiece.text = mode_paiement_id = "";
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
          'Liste des dépenses',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              height: MediaQuery.of(context).size.height / 1.2,
              child: SingleChildScrollView(
                  child: FutureBuilder(
                future: depenses,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text("Error : ${snapshot.error}");
                  } else {
                    dataLenght = snapshot.data!.length;
                    return DataTable(
                        columns: const [
                          DataColumn(label: Text('Code')),
                          DataColumn(label: Text('Date dépense')),
                          DataColumn(label: Text('Type de dépense')),
                          DataColumn(label: Text('Caisse')),
                          DataColumn(label: Text('Montant')),
                          DataColumn(label: Text('Mode de paiement')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: snapshot.data!.map((depense) {
                          return DataRow(cells: [
                            DataCell(Text('${depense['code'] ?? ""}')),
                            DataCell(Text('${depense['date_depense'] ?? ""}')),
                            DataCell(Text('${depense['type'] ?? ""}')),
                            DataCell(Text('${depense['caisse'] ?? ""}')),
                            DataCell(Text('${depense['montant']??0}')),
                            DataCell(Text('${depense['mode'] ?? ""}')),
                            DataCell(
                              depense['comptabilise'] == null
                                  ? Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.black,
                                          ),
                                          onPressed: () {
                                            editForm(depense['id']);
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            confirmDelete(context, "depenses",
                                                depense['id']);
                                            defaultData();
                                          },
                                        ),
                                      ],
                                    )
                                  : SizedBox(),
                            ),
                          ]);
                        }).toList());
                  }
                },
              )),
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
                        defaultData();
                      }
                    },
                    icon: Icon(Icons.chevron_left),
                    label: Text('Prècédent')),
                ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            (dataLenght == pageSize)
                                ? Colors.deepOrange.shade200
                                : Colors.white)),
                    onPressed: () async {
                      if (dataLenght == pageSize) {
                        pageNumber++;
                        defaultData();
                      }
                    },
                    icon: Icon(Icons.chevron_right),
                    label: Text('Suivant'))
              ],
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
          title: const Text('Dépense'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.height / 2,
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
                          padding: const EdgeInsets.all(5),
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
                            controller: dateDepense,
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
                                label: Text("Type de depense"),
                                border: OutlineInputBorder()),
                            value: type_depense_id,
                            onChanged: (String? newValue) async {
                              setState(() {
                                type_depense_id = newValue!;
                              });
                            },
                            validator: (value) =>
                                (value == "") ? 'Champ obligatoire ' : null,
                            items: typeDepenses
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
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: TextFormField(
                            validator: (value) => value!.isEmpty?'Montant obligatoire':null,
                            controller: montant,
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
                          padding: const EdgeInsets.all(5),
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
                            items: mode_paiements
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
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: TextFormField(
                            controller: refPiece,
                            decoration: const InputDecoration(
                                hintText: '',
                                label: Text('Réference'),
                                border: OutlineInputBorder()),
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
                            controller: comment,
                            decoration: const InputDecoration(
                                hintText: '',
                                label: Text('Comment'),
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
