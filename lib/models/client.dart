import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';

class Client {
  String? id;
  String? code;
  String? denomination;
  String? nb_commerce;
  String? nb_contribuable;
  String? address_phy;
  String? boite_postale;
  String? phone_fix;
  String? phone_mobil_1;
  int? defaut;
  String? faxe;
  String? address_mail;
  String? boutique_id;
  double? solde_initial;
  int? synchronise;

  Client(
      {required this.id,
      this.code,
      required this.denomination,
      this.nb_commerce,
      this.nb_contribuable,
      this.address_phy,
      this.boite_postale,
      this.phone_fix,
      this.phone_mobil_1,
      this.defaut,
      this.faxe,
      required this.address_mail,
      required this.boutique_id,
      this.solde_initial,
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
      "phone_mobil": phone_mobil_1,
      "defaut": defaut,
      "faxe": faxe,
      "address_mail": address_mail,
      "boutique_id": boutique_id,
      "synchronise": synchronise,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
    };
  }
}

Future<List<Map<String, dynamic>>> clientSearch(String search) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
    SELECT * FROM clients WHERE code LIKE '%$search%' OR ( denomination LIKE '%$search%' OR phone_mobil LIKE '%$search%')
    ''');
  return datas; */
    return [];
}


