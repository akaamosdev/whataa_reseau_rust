import 'package:whataa/views/stocks/create.dart';
import 'package:whataa/views/stocks/mve.dart';
import 'package:flutter/material.dart';

import 'edition.dart';
import 'inventaire.dart';

class StockIndexPage extends StatefulWidget {
  const StockIndexPage({super.key});

  @override
  State<StockIndexPage> createState() => _StockIndexPageState();
}

class _StockIndexPageState extends State<StockIndexPage> {
  void loadData() async {}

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
              opacity: 1),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: MediaQuery.of(context).size.width / 3,
                width: MediaQuery.of(context).size.width / 2.5,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2,
                    children: [
                      _itemContainer(
                          'assets/images/documentation.png', 'Entrée de stock',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const MVEntreeIndexPage(
                                  type: 31,
                                )));
                      }),
                      _itemContainer(
                          'assets/images/documentation.png', 'Sortie de stock',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const MVEntreeIndexPage(
                                  type: 32,
                                )));
                      }),
                      _itemContainer(
                          'assets/images/documentation.png', 'Inventaire', () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => InventaireIndexPage()));
                      }),
                      _itemContainer('assets/icons/paper.png', 'Editions', () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => EditionStockPage()));
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed("/dashboard");
        },
        child: const Icon(Icons.arrow_back),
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
                  style: const TextStyle(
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
