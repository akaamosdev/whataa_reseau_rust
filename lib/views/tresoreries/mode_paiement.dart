import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/mode_paiement.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class ModePaiementPage extends StatefulWidget {
  const ModePaiementPage({super.key});

  @override
  State<ModePaiementPage> createState() => _ModePaiementPageState();
}

class _ModePaiementPageState extends State<ModePaiementPage> {
  final GlobalKey<FormState> formKey =GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  List<Map<String,dynamic>> familles=[];
  String _id='',famille='mode_paiements';
  
  bool edit=false;
  void defaultData() async{
    var ints= await lastId(famille);
    var fam= await familleAll(famille);
    if (!edit) {
      setState(() {
        _code.text=ints.toString().padLeft(4,'0');
        _name.text="";
        edit=false;
      });
    } else {
      
      
    }
    familles=[];
    setState(() {
        familles=fam;
    });
  }
  void editForm(String id) async{
    var fam= await familleById(famille, id);
    setState(() {
      edit=true;
      _id=id;
      _name.text=fam['name'];

    });
    _showForm(context);
  }
  void storeForm() async{
    var uuid= edit? _id :Uuid().v4();
    var famil=ModePaiement(id: uuid,  name: _name.text, compagny_id: await getCompagnyId(), synchronise: 0);
    int fami;
    if (!edit) {
      fami= await familleInsert(famil,famille);
    } else {
      fami= await familleUpdate(famil,famille);
    }
    if (fami!=0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Elément enregistré avec succès')));
      defaultData();

      Navigator.of(context).pop();
      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur inattendu')));
      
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
          'Mode de paiement',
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
                            child: Text('Mode de paiement '))),
                    DataColumn(
                        label: SizedBox(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text('Action'))),
                  ],
                  
                  rows: 
                  List<DataRow>.generate(
                    familles.length,
                    (index) => DataRow(cells: [
                      DataCell(Text('${familles[index]['name']??""}')),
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
                icon: Icon(Icons.close),
                label: const Text('Fermer'),
              ),
              ElevatedButton.icon(
                style: ButtonStyle(backgroundColor: WidgetStateProperty.all(Colors.green)),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    storeForm();
                  }
                  
                },
                icon: Icon(Icons.check,color: Colors.white,) ,
                label: Text('Valider',style: TextStyle(color: Colors.white),),
                
              ),
            ],
          );
        },
        barrierDismissible: false,
        );
  }
  
}
