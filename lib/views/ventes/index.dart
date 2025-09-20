import 'package:whataa/views/ventes/bc.dart';
import 'package:whataa/views/ventes/bl.dart';
import 'package:whataa/views/ventes/exports/edition.dart';
import 'package:whataa/views/ventes/facture.dart';
import 'package:whataa/views/ventes/reglements/index.dart';
import 'package:whataa/views/ventes/retour.dart';
import 'package:flutter/material.dart';

class VenteIndexPage extends StatefulWidget {
  const VenteIndexPage({super.key});

  @override
  State<VenteIndexPage> createState() => _VenteIndexPageState();
}

class _VenteIndexPageState extends State<VenteIndexPage> {
  void loadData() async {}

  @override
  void initState() {
    loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.of(context).pushNamed("/dashboard");
        }, icon: Icon(Icons.arrow_back)),
        automaticallyImplyLeading: true,
        title: Text("Mouvement de vente"),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: MediaQuery.of(context).size.width / 2.5,
                width: MediaQuery.of(context).size.width / 2.5,
                decoration: BoxDecoration(
                    color: Colors.white,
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
                      _itemContainer(
                          'assets/images/documentation.png', 'Devis client',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const BCVenteIndexPage()));
                      }),
                      _itemContainer(
                          'assets/images/documentation.png', 'Bon de sortie',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const BLVenteIndexPage()));
                      }),
                      _itemContainer(
                          'assets/images/documentation.png', 'Facture de vente',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const FAClientIndexPage()));
                      }),
                      _itemContainer(
                          'assets/icons/payment-method.png', 'Règlements', () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const ReglementClientIndex()));
                      }),
                      _itemContainer('assets/icons/swap.png', 'Retours clients',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const RMVenteIndexPage()));
                      }),
                      _itemContainer('assets/icons/paper.png', 'Editions', () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const EditionIndexClientPage()));
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemContainer(String iconImg, String title, Function onTap) {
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
                  iconImg,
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
