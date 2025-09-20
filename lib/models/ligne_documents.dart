
import 'package:intl/intl.dart';

class LigneDocument {
  String? id;
  String? document_id;
  String? article_id;
  double? prix_achat_ttc;
  double? qte;
  double? qte_mvt_stock;
  double? prix_vente_ttc;
  double? taux_remise;
  double? montant_ttc;
  double? montant_remise;
  double? montant_net;
  double? prix_vente_standard;
  double? prix_achat_standard;
  double? qte_last_stock;
  int? synchronise;
  int? achever;

  LigneDocument(
      {this.id,
      this.document_id,
      this.article_id,
      this.prix_achat_ttc,
      this.qte,
      this.qte_mvt_stock,
      this.prix_vente_ttc,
      this.taux_remise,
      this.montant_ttc,
      this.montant_remise,
      this.montant_net,
      this.prix_vente_standard,
      this.prix_achat_standard,
      this.qte_last_stock,
      required this.synchronise,
      this.achever});
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "document_id": document_id,
      "article_id": article_id,
      "prix_achat_ttc": prix_achat_ttc,
      "qte": qte,
      "qte_mvt_stock": qte_mvt_stock,
      "prix_vente_ttc": prix_vente_ttc,
      "taux_remise": taux_remise,
      "montant_ttc": montant_ttc,
      "montant_remise": montant_remise,
      "montant_net": montant_net,
      "prix_vente_standard": prix_vente_standard,
      "prix_achat_standard": prix_achat_standard,
      "qte_last_stock": qte_last_stock,
      "synchronise": synchronise,
      "achever": achever,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
    };
  }

  //convert to json
  factory LigneDocument.fromJson(Map<String, dynamic> json) {
    return LigneDocument(
      id: json['article']['id'],
      document_id: json['article']['document_id'],
      article_id: json['article']['article_id'],
      prix_achat_ttc: json['article']['prix_achat_ttc'],
      qte: json['article']['qte'],
      qte_mvt_stock: json['article']['qte_mvt_stock'],
      prix_vente_ttc: json['article']['prix_vente_ttc'],
      taux_remise: json['article']['taux_remise'],
      montant_ttc: json['article']['montant_ttc'],
      montant_remise: json['article']['montant_remise'],
      montant_net: json['article']['montant_net'],
      prix_vente_standard: json['article']['prix_vente_standard'],
      prix_achat_standard: json['article']['prix_achat_standard'],
      achever: json['article']['achever'],
      synchronise: json['article']['synchronise'],
    );
  }
}
