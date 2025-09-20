import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/views/tresoreries/caisse.dart';
import 'package:flutter/material.dart';
import 'package:whataa/views/tresoreries/edition.dart';

class TresorerieIndexPage extends StatefulWidget {
  const TresorerieIndexPage({super.key});

  @override
  State<TresorerieIndexPage> createState() => _TresorerieIndexPageState();
}

class _TresorerieIndexPageState extends State<TresorerieIndexPage> {
  late List<Map<String, dynamic>> clients = [];
  String table = "clients";

  void loadData() async {
    var fours = await constantAll(table: table);
    setState(() {
      clients.addAll(fours);
    });
  }

  @override
  void initState() {
    loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage("assets/images/back02.jpg"),
                  fit: BoxFit.cover)),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: Container(
                height: MediaQuery.of(context).size.width / 2.5,
                width: MediaQuery.of(context).size.width / 2.5,
                decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2,
                    children: [
                      _itemContainer('Caisses', () {
                        Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CaissePage()));
                      }),
                      _itemContainer('Mode paiement', () {
                        Navigator.of(context).pushNamed("/mode-paiement");
                      }),
                      _itemContainer('Type de charge', () {
                        Navigator.of(context).pushNamed("/type-charge");
                      }),
                      _itemContainer('Depense', () {
                        Navigator.of(context).pushNamed("/depense");
                      }),
                      _itemContainer('Edition', () {
                        navigation(EditionTresoreriePage(), context);
                      }),
                    ],
                  ),
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).pushNamed("/dashboard");
              },
              label: Icon(Icons.arrow_back),
              tooltip: "Retour",
            ),
            // floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
            /*  floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ClientCreatePage(
                      clientId: "",
                    )));
          },
          child: Icon(Icons.add),
        ), */
          ),
        ),
      ],
    );
  }

  Widget _itemContainer(String title, Function onTap) {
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
                Icon(
                  Icons.document_scanner,
                  size: 50,
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
