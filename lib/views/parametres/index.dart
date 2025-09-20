import 'package:shared_preferences/shared_preferences.dart';
import 'package:whataa/auth/login.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/loading.dart';
import 'package:whataa/views/parametres/create.dart';
import 'package:whataa/views/parametres/customise.dart';
import 'package:whataa/views/parametres/depot.dart';
import 'package:flutter/material.dart';

class ParametreIndexPage extends StatefulWidget {
  const ParametreIndexPage({super.key});

  @override
  State<ParametreIndexPage> createState() => _ParametreIndexPageState();
}

class _ParametreIndexPageState extends State<ParametreIndexPage> {
  String compagnyId = "";
  late List<Map<String, dynamic>> clients = [];
  void loadData() async {
    var com = await getCompagnyId();
    setState(() {
      compagnyId = com;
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
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg-naturel-03.jpg"),
            fit: BoxFit.cover,
            opacity: 1,
          ),
        ),
        child: Center(
          child: Container(
            height: MediaQuery.of(context).size.height / 2,
            width: MediaQuery.of(context).size.width / 2.5,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 60),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2,
                children: [
                  _itemContainer('', 'Entreprise', () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => CreateCompagnyPage(compagnyId: compagnyId),
                      ),
                    );
                  }),
                  _itemContainer('', 'Dépôt de stockage', () async {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => DepotPage()));
                  }),
                  _itemContainer('', 'Personnalisations', () async {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => CustomisePage()));
                  }),
                  _itemContainer('', 'Changer d\'ordinateur', () async {
                    await confirmDeleteLicence(context);
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed("/dashboard");
        },
        child: Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _itemContainer(String nbPaye, String title, Function onTap) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
      ),
      child: GestureDetector(
        onTap: () => onTap(),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.document_scanner, size: 50),

                Text(title, style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> confirmDeleteLicence(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirmation"),
          content: Text("Vous êtes sûr de vouloir changer d'appareil ?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Non');
              },
              child: const Text('Non'),
            ),
            TextButton(
              onPressed: () async {
                SharedPreferences pref = await SharedPreferences.getInstance();
                var stat = await removeKeyLicenceApi(
                  pref.getString("keyLicence")!,
                );
                if (stat) {
                  await pref.remove("keyLicence");
                  await pref.remove("categoryLicence");
                  logout().then(
                    (value) => {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      ),
                    },
                  );
                  Navigator.pop(context, 'Oui');
                }else{
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Veuillez vous connecter à l'internet et ressayer..")));
                }
              },
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );
  }
}
