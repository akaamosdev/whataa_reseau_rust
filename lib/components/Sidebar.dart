import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const Sidebar({super.key, required this.selectedIndex, required this.onDestinationSelected});

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home),
          label: Text('Tableau de bord'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Entreprise'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Article'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Fournisseurs'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Clients'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Achats'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text('Vente'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text('Stocks'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text('Comptoir'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.money),
          label: Text('Trésorerie'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.group),
          label: Text('Utilisateurs'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.logout),
          label: Text('Déconnexion'),
        ),
      ],
    );
  }
}
