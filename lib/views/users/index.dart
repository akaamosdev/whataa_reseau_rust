import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/user.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class UserIndexPage extends StatefulWidget {
  const UserIndexPage({super.key});

  @override
  State<UserIndexPage> createState() => _UserIndexPageState();
}

class _UserIndexPageState extends State<UserIndexPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  List<Map<String, dynamic>> sous_familles = [];
  List<Map<String, dynamic>> depots = [
    {'id': '', 'name': 'Choisir...'}
  ];
  int roleId = 0;
  String depotId = "";
  bool showPWD = false;
  late Future<List<Map<String, dynamic>>> users = usersAll("");
  bool edit = false;

  void defaultData() async {
    var deps = await depotAllByDefaut();
    users = usersAll("");
    setState(() {
      depots.addAll(deps);
      depotId = deps.length == 1 ? deps.first['id'] : '';
      edit = false;
    });
  }

  void editForm(String id) async {
    var use = await familleById("users", id);
    setState(() {
      edit = true;
      name.text = use['name'];
      phone.text = use['phone'];
      email.text = use['email'];
      password.text = use['password'];
      roleId = use['role_id'];
      depotId = use['depot_id'];
    });
    _showForm(context);
  }

  void storeForm() async {
    var userC = User(
        id: Uuid().v4(),
        name: name.text,
        phone: phone.text,
        email: email.text,
        password: password.text,
        boutique_id: await getBoutiqueId(),
        role_id: roleId,
        depot_id: roleId == 1 ? "" : depotId,
        statut: 1,
        synchronise: 0);
    if (!edit) {
      constantInsert(userC, "users");
    } else {
      constantUpdate(userC, "users");
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Elément enregistré avec succès')));
    defaultData();
    resetForm();
    Navigator.of(context).pop();
  }

  resetForm() {
    name.text = phone.text = email.text = password.text = "";
    roleId = 0;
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
        automaticallyImplyLeading: false,
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/dashboard');
            },
            icon: const Icon(Icons.arrow_back)),
        elevation: 5,
        title: const Text(
          'Liste des utilisateurs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            width: MediaQuery.of(context).size.width / 4.5,
            child: TextFormField(
              onChanged: (value) {
                setState(() {
                  users = usersAll(value);
                });
              },
              decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  suffixIcon: MouseRegion(
                    child: Icon(Icons.search),
                  )),
            ),
          )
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
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FutureBuilder(
                      future: users,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Text("${snapshot.error}");
                        } else {
                          return DataTable(
                            columns: const [
                              DataColumn(label: Text('Nom d\'utilisateur ')),
                              DataColumn(label: Text('Téléphone ')),
                              DataColumn(label: Text('Email ')),
                              DataColumn(label: Text('Role ')),
                              DataColumn(label: Text('Action')),
                            ],
                            rows: snapshot.data!
                                .map(
                                  (user) => DataRow(cells: [
                                    DataCell(Text('${user['name']}')),
                                    DataCell(Text('${user['phone']}')),
                                    DataCell(Text('${user['email']}')),
                                    DataCell(Text(user['role_id'] == 1
                                        ? "Gérant"
                                        : "Caissier")),
                                    DataCell(Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.black,
                                          ),
                                          onPressed: () {
                                            editForm(user['id']);
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            if (user['artId'] == null) {
                                              confirmeTable(context, "users",
                                                  user['id'], famillePaginate);
                                            } else {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(const SnackBar(
                                                      content: Text(
                                                          'Désolé ne pouvez pas supprimer cet élément.')));
                                            }
                                          },
                                        ),
                                      ],
                                    )),
                                  ]),
                                )
                                .toList(),
                          );
                        }
                      })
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
            width: MediaQuery.of(context).size.width / 2.5,
            height: MediaQuery.of(context).size.width / 2.9,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Nom d\'utilisateur'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: phone,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Téléphone'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: email,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Email'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: password,
                      decoration: const InputDecoration(
                          hintText: '',
                          label: Text('Mot de passe'),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: DropdownButtonFormField<int>(
                        decoration: inputDecoDrop('Roles'),
                        value: roleId,
                        onChanged: (int? newValue) {
                          setState(() {
                            roleId = newValue!;
                          });
                        },
                        validator: (value) =>
                            (value! == 0) ? 'Champ obligatoire ' : null,
                        items: const [
                          DropdownMenuItem(
                            value: 0,
                            child: Text('Choisir...'),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text('Caissier(ère)'),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text('Gérant(e)'),
                          ),
                        ]),
                  ),
                  depots.length > 2
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: DropdownButtonFormField<String>(
                              decoration: inputDecoDrop("Dépôt de stockage"),
                              validator: (value) =>
                                  (value! == "") ? 'Champ obligatoire ' : null,
                              value: depotId,
                              items: depots
                                  .map((dep) => DropdownMenuItem<String>(
                                        value: dep['id'],
                                        child: Text(dep['name']),
                                      ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  depotId = value!;
                                });
                              }),
                        )
                      : Text("")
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
