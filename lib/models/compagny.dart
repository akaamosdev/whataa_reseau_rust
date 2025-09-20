
import 'package:intl/intl.dart';

class Compagny {
  String? id;
  String? denomination;
  String? cigle;
  String? date_created;
  String? capital_so;
  int? statut_juridique_id;
  String? nb_contribuable;
  String? nb_commerce;
  String? secteur_act;
  String? responsable;
  String? address_phy;
  String? phone_fix;
  String? phone_mobil;
  double? taux_tva;
  double? taux_airsi;
  String? address_mail;
  String? logo;
  int? sale_negative; //0=pas de vente negative, 1=vente negative
  int? synchronise;

  Compagny({
    required this.id,
    required this.denomination,
    required this.cigle,
    required this.date_created,
    required this.capital_so,
    required this.statut_juridique_id,
    required this.nb_contribuable,
    required this.nb_commerce,
    required this.secteur_act,
    required this.responsable,
    required this.address_phy,
    required this.phone_fix,
    required this.phone_mobil,
    required this.taux_tva,
    required this.taux_airsi,
    required this.address_mail,
    required this.logo,
    required this.sale_negative,
    required this.synchronise,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "denomination": denomination,
      "cigle": cigle,
      "date_created": date_created,
      "capital_so": capital_so,
      "statut_juridique_id": statut_juridique_id,
      "nb_contribuable": nb_contribuable,
      "nb_commerce": nb_commerce,
      "secteur_act": secteur_act,
      "responsable": responsable,
      "address_phy": address_phy,
      "phone_fix": phone_fix,
      "phone_mobil": phone_mobil,
      "taux_tva": taux_tva,
      "taux_airsi": taux_airsi,
      "address_mail": address_mail,
      "logo": logo,
      "sale_negative": sale_negative,
      "synchronise": synchronise,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
    };
  }
}
