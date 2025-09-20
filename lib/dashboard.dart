import 'package:whataa/api/function_api.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/index.dart';
import 'package:whataa/views/articles/product.dart';
import 'package:whataa/views/parametres/index.dart';
import 'package:whataa/views/stocks/index.dart';
import 'package:whataa/views/ventes/index.dart';
import 'package:flutter/material.dart';

import 'components/Sidebar.dart';
import 'controllers/user_controller.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;
  PageController pageController = PageController();
  String name = "", email = "", userId = "";
  String compagnyId = "";
  String categoryLicence = "";

  void _getData() async {
    /*  var articles = await articleAll(0,0);
    print(articles.first.price_achat); */
    var com = await getCompagnyId();
    var nam = await userCurrent();
    var catLicen = await getCategoryLicence();
    setState(() {
      userId = nam[0];
      name = nam[1];
      email = nam[2];
      compagnyId = com;
      categoryLicence = catLicen;
    });
  }

  @override
  void initState() {
    
    _getData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Text('Tableau de bord'),
            categoryLicence.isNotEmpty && categoryLicence != "1"
                ? Row(
                    children: [
                      TextButton.icon(
                          onPressed: () {
                            synchroniseApi();
                          },
                          icon: const Icon(Icons.sync),
                          label: const Text('Synchroniser')),
                      TextButton.icon(
                          onPressed: () async {
                            await actualiseData(userId);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Données actualisées avec succès')));
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Actualiser'))
                    ],
                  )
                : const Text(""),
          ],
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                name,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                email,
                style: const TextStyle(color: Colors.black),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
                child: Image.asset(
              'assets/icons/arbre.png',
              fit: BoxFit.contain,
            )),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height + 200,
          child: Row(
            children: [
              Sidebar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (int index) {
                  switch (index) {
                    case 1:
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const ParametreIndexPage()));
                      break;
                    case 2:
                      Navigator.pushNamed(context, '/product');
                      break;
                    case 3:
                      Navigator.pushNamed(context, '/fournisseur');
                      break;
                    case 4:
                      Navigator.pushNamed(context, '/client');
                      break;
                    case 5:
                      Navigator.pushNamed(context, '/achats');
                      break;
                    case 6:
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const VenteIndexPage()));
                      break;
                    case 7:
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const StockIndexPage()));
                      break;
                    case 8:
                      Navigator.pushNamed(context, '/comptoir');
                      break;
                    case 9:
                      Navigator.pushNamed(context, '/tresorerie');
                      break;
                    case 10:
                      Navigator.pushNamed(context, '/user/index');
                      break;
                    case 11:
                      confirmeLogout(context);
                      break;

                    default:
                  }
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
              const VerticalDivider(thickness: 1, width: 1),
              Expanded(
                child: _getPage(_selectedIndex),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getPage(int index) {
    // Implement page content based on the selected index
    switch (index) {
      case 0:
        return const IndexPage();
      case 1:
        return const ProductPage();
      default:
        return Container();
    }
  }
}
