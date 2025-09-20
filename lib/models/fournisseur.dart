import 'package:intl/intl.dart';
import 'package:whataa/data_helpers/dbase_second.dart';

class Fournisseur {
  String? id;
  String? code;
  String? denomination;
  String? nb_commerce;
  String? nb_contribuable;
  String? address_phy;
  String? boite_postale;
  String? phone_fix;
  String? phone_mobil;
  String? faxe;
  String? address_mail;
  String? boutique_id;
  int? synchronise;

  Fournisseur(
      {required this.id,
      this.code,
      required this.denomination,
      this.nb_commerce,
      this.nb_contribuable,
      this.address_phy,
      this.boite_postale,
      this.phone_fix,
      this.phone_mobil,
      this.faxe,
      required this.address_mail,
      this.boutique_id,
      required this.synchronise});

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "denomination": denomination,
      "code": code,
      "nb_commerce": nb_commerce,
      "nb_contribuable": nb_contribuable,
      "address_phy": address_phy,
      "boite_postale": boite_postale,
      "phone_fix": phone_fix,
      "phone_mobil": phone_mobil,
      "faxe": faxe,
      "address_mail": address_mail,
      "boutique_id": boutique_id,
      "synchronise": synchronise,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
    };
  }

  factory Fournisseur.fromJson(Map<String, dynamic> json) {
    return Fournisseur(
        id: json['id'],
        denomination: json['denomination'],
        address_mail: json['address_mail'],
        synchronise: json['synchronise']);
  }
}

Future<double>soldeFournisseur(String fournisseurId) async{
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT COALESCE(docs.mont_achat,0)-COALESCE(t_regles.all_regle,0)+COALESCE(retours.mont_retour,0) AS solde FROM 
  fournisseurs
  LEFT JOIN (
  SELECT SUM(t_regles.montant) AS all_regle,fournisseur_id FROM reglements AS t_regles
   GROUP BY t_regles.fournisseur_id 
  ) AS t_regles ON t_regles.fournisseur_id=fournis.id

  LEFT JOIN (
  SELECT SUM(docs.montant_net) AS mont_achat,fournisseur_id,type_doc FROM documents AS docs
  WHERE docs.type_doc=1 GROUP BY docs.fournisseur_id 
  ) AS docs ON docs.fournisseur_id=fournis.id

  LEFT JOIN (
    SELECT SUM(docs.montant_net) AS mont_retour,fournisseur_id,type_doc FROM documents AS retours
    WHERE docs.type_doc=14 GROUP BY docs.fournisseur_id 
    ) AS retours ON docs.fournisseur_id=fournis.id

  WHERE regles.id='$fournisseurId' 
  GROUP BY fournisseurs.id
  
  '''); */
  return 0;
}
