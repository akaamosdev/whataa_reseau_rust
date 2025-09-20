import 'package:flutter/material.dart';
import 'package:whataa/styles.dart';

class HomeUser extends StatefulWidget {
  const HomeUser({super.key});

  @override
  State<HomeUser> createState() => _HomeUserState();
}

class _HomeUserState extends State<HomeUser> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.of(context).size.width / 6,
              height: MediaQuery.of(context).size.height,
              decoration: BoxDecoration(color: bgSide),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Tableau de bord",
                      style: TextStyle(color: cSide, fontWeight: tBold),
                    ),
                  ),
                  SizedBox(height: 10),
                  ListTile(
                    leading: Icon(
                      Icons.production_quantity_limits,
                      color: cSide,
                    ),
                    title: Text("Liste des articles", style: styleSide),
                    onTap: () {
                      print("ok");
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.production_quantity_limits,
                      color: cSide,
                    ),
                    title: Text("Clients", style: styleSide),

                    onTap: () {
                      print("ok");
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.production_quantity_limits,
                      color: cSide,
                    ),
                    title: Text("Fournisseurs", style: styleSide),
                    onTap: () {
                      print("ok");
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment:MainAxisAlignment.spaceBetween, // espace entre top et bottom
                children: [
                  // ---- Haut ----
                  Container(
                    padding: EdgeInsets.all(10),
                    height: 40,
                    decoration: BoxDecoration(color: cSide),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Soyez les bienvenues"),
                        Column(children: [Text("Amos Aka")]),
                      ],
                    ),
                  ),

                  // ---- Bas (Footer) ----
                  Container(
                    height: double.infinity,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white12),
                    child: Center(
                      child: Text(
                        "Whataa tout droit reservé",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
