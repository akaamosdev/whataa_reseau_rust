import 'package:uuid/uuid.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/models/reglement_documents.dart';

Future<void> storeReg(Map<String,dynamic> regleInfo,) async {
    try {
      var reg = Reglement(
      id: const Uuid().v4(),
      boutique_id: await getBoutiqueId(),
      user_id: await userCurrentId(),
      document_id: regleInfo['docId'],
      caisse_id: await caisseDefault(),
      reglement_num: regleInfo['reglement_num'],
      reglement_date: regleInfo['dateToday'],
      montant: regleInfo['sumTotal'],
      fournisseur_id: "",
      client_id: regleInfo['client_id'],
      mode_paiement_id: regleInfo['modePaimentId'],
      synchronise: 0,
    );

    var regleDoc = ReglementDocument(
      id: const Uuid().v4(),
      reglement_id: reg.id,
      document_id: regleInfo['docId'],
      synchronise: 0,
      montant: regleInfo['sumTotal'],
    );
    await constantInsert(regleDoc, 'reglement_documents');

    await reglementInsert(reg);
    } catch (e) {
      print(e.toString());
    }

    
  }
