import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/views/achats/bc/index.dart';
import 'package:whataa/views/achats/bl/index.dart';
import 'package:whataa/views/achats/editions/index.dart';
import 'package:whataa/views/achats/facture/index.dart';
import 'package:whataa/views/achats/retour/index.dart';
import 'package:whataa/views/reglements/index.dart';
import 'package:flutter/material.dart';

class AchatIndexPage extends StatefulWidget {
  const AchatIndexPage({super.key});

  @override
  State<AchatIndexPage> createState() => _AchatIndexPageState();
}

class _AchatIndexPageState extends State<AchatIndexPage> {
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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Mouvement d'achat"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage("assets/images/bg-naturel-03.jpg"),
              fit: BoxFit.cover,
              opacity: 1),
        ),
        child: Center(
          child: Container(
            height: MediaQuery.of(context).size.width / 2.5,
            width: MediaQuery.of(context).size.width / 2.5,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2,
                children: [
                  _itemContainer(
                      'assets/images/documentation.png', 'Bon de commande', () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const BCFournisseurIndexPage()));
                  }),
                  _itemContainer(
                      'assets/images/documentation.png', 'Bon de livraison',
                      () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const BLFournisseurIndexPage()));
                  }),
                  _itemContainer(
                      'assets/images/documentation.png', 'Facture d\'achat',
                      () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const FAFournisseurIndexPage()));
                  }),
                  _itemContainer(
                      'assets/icons/payment-method.png', 'Règlements', () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const ReglementIndexPage()));
                  }),
                  _itemContainer(
                      'assets/icons/swap.png', 'Retours fournisseurs', () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const RetourFournisseurIndexPage()));
                  }),
                  _itemContainer('assets/icons/paper.png', 'Editions', () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const EditionAchatPage()));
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

  Widget _itemContainer(String icon, String title, Function onTap) {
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
                Image.asset(
                  icon,
                  fit: BoxFit.cover,
                  height: 60,
                ),
                /* Text(
                  '$nb_paye',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ), */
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
