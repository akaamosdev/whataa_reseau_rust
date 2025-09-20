import 'package:whataa/auth/key_licence.dart';
import 'package:whataa/home_user.dart';
import 'package:whataa/views/articles/create.dart';
import 'package:whataa/views/articles/familles/index.dart';
import 'package:whataa/views/articles/marque.dart';
import 'package:whataa/views/articles/product.dart';
import 'package:whataa/views/articles/unite.dart';
import 'package:whataa/auth/login.dart';
import 'package:whataa/comptoir.dart';
import 'package:whataa/dashboard.dart';
import 'package:whataa/views/achats/bc/index.dart';
import 'package:whataa/views/achats/facture/index.dart';
import 'package:whataa/views/achats/index.dart';
import 'package:whataa/views/clients/index.dart';
import 'package:whataa/views/fournisseurs/index.dart';
import 'package:whataa/loading.dart';
import 'package:whataa/views/articles/sous_famille.dart';
import 'package:whataa/views/tresoreries/depense.dart';
import 'package:whataa/views/tresoreries/index.dart';
import 'package:whataa/views/tresoreries/mode_paiement.dart';
import 'package:whataa/views/tresoreries/type_charge.dart';
import 'package:whataa/views/users/index.dart';
import 'package:whataa/views/ventes/index.dart';
import 'package:flutter/material.dart';

final Map<String, WidgetBuilder> routes = {
  '/home_user': (context) => HomeUser(),
  '/loading': (context) => Loading(),
  '/login': (context) => LoginScreen(),
  '/dashboard': (context) => Dashboard(),
  '/comptoir': (context) => ComptoirPage(),
  '/product': (context) => ProductPage(),
  '/fournisseur': (context) => FournisseurPage(),
  '/famille': (context) => FamilleIndexPage(),
  '/sous-famille': (context) => SousFamilleIndexPage(),
  '/unite': (context) => UnitePage(),
  '/marque': (context) => MarquePage(),
  '/achats': (context) => AchatIndexPage(),
  '/tresorerie': (context) => TresorerieIndexPage(),
  '/achats/bc': (context) => BCFournisseurIndexPage(),
  '/client': (context) => ClientPage(),
  '/create/produit': (context) => CreateArticle(
        articleId: "",
        article_boutiq_id: "",
      ),
  '/mode-paiement': (context) => ModePaiementPage(),
  '/caisse': (context) => ClientPage(),
  '/type-depense': (context) => ClientPage(),
  '/depense': (context) => DepenseIndexPage(),
  '/type-charge': (context) => TypeChargePage(),
  //document
  '/achats/facture/index': (context) => FAFournisseurIndexPage(),
  '/ventes': (context) => VenteIndexPage(),
  '/user/index': (context) => UserIndexPage(),

  //dotest
  '/dotest': (context) => KeyLicencePage(),
};
