import 'package:uuid/uuid.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';

double calTotaux(List<LigneDocCu> lignes) {
  double total = lignes.fold(0, (sum, ligne) => sum + ligne.total!);

  return total;
}

double calRemise(List<LigneDocCu> lignes) {
  return lignes.fold(0, (sum, ligne) => sum + ligne.montantRemise!);
}

double calQty(List<LigneDocCu> lignes) {
  return lignes.fold(0, (sum, ligne) => sum + ligne.qty!);
}

Future<void> approuveDocCusto(String documentId, int typeDoc) async {
  var docs = await documentClientById(documentId: documentId);
  var doc = docs[0];
  var code="";
  switch (typeDoc) {
    case 22:
      code="BS";
      break;
    case 2:
      code="FAC";
      break;
    default:
  }
  var docNew = Document(
    id: Uuid().v4(),
    user_id: await getUserId(),
    document_num: await numeroDocumentTable(typeDoc, code),
    type_doc: typeDoc,
    nombre_article: doc['nombre_article'],
    montant_net: doc['montant_net'],
    montant_ttc: doc['montant_ttc'],
    montant_remise: doc['montant_remise'],
    montant_airsi: doc['montant_airsi'],
    montant_tva: doc['montant_tva'],
    fournisseur_id: null,
    doc_parent_id: documentId,
    client_id: doc['client_id'],
    document_date: doc['document_date'],
    depot_id: doc['depot_id'],
    boutique_id: await getBoutiqueId(),
    synchronise: 0,
  );


  List<LigneDocument> ligs =
  (docs[1] as List).map((lig)=>
  LigneDocument(
      id: Uuid().v4(),
      document_id: lig['document_id'],
      article_id:lig['article_id'],
      prix_achat_ttc: lig['prix_achat_ttc'],
      prix_vente_ttc:  lig['prix_vente_ttc'],
      qte:  lig['qte'],
      qte_mvt_stock:typeDoc==22? -1* double.parse(lig['qte'].toString()):0.0,
      taux_remise:  lig['taux_remise'],
      montant_ttc: lig['montant_ttc'],
      montant_net: lig['montant_net'],
      montant_remise: lig['montant_remise'],
      achever: 1,
      synchronise: 0,
    )).toList();
 
 await saveDocumentWithLignes(docNew, ligs, null);
}
 