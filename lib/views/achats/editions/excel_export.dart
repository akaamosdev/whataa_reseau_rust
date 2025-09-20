import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/views/achats/editions/export/request_achat_export.dart';
void achatExcel(
  int step,
  BuildContext context,
  String startDate,
  String endDate,
  String fournisseurId,
) async {
  // Create Excel workbook
  var excel = Excel.createExcel();
  var titleDoc = "";
  // Add a sheet
  Sheet sheetObject = excel['Sheet1'];
  switch (step) {
    case 0:
      titleDoc = await _achatByProduct(sheetObject, startDate, endDate);
      break;
    case 1:
      titleDoc = await _achatFacture(sheetObject, startDate, endDate,fournisseurId);
      break;
    case 2:
      titleDoc = await _regleFournisseurs(sheetObject, startDate, endDate, fournisseurId);
      break;
    case 3:
      titleDoc = await _creditDettes(sheetObject);
      break;
    default:
  }

  await writeFileExcel(excel, "$titleDoc.xlsx");
  msgScalfold(context, "Document enregistré avec succès");
}

Future<String> _achatByProduct(Sheet sheetObject, startDate, endDate) async {
  List<Map<String, dynamic>> data = await cumulBuyByProductPeriode(
    startDate,
    endDate,
  );
  sheetObject.appendRow([
    TextCellValue("Code barre"),
    TextCellValue("Désignation"),
    TextCellValue("Quantité"),
    TextCellValue("Remise"),
    TextCellValue("Achat"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(data[index]['code_bar'].toString()),
      TextCellValue(data[index]['name'].toString()),
      DoubleCellValue(data[index]['sum_qte'].toDouble()),
      DoubleCellValue(data[index]['sum_remise'].toDouble()),
      DoubleCellValue(data[index]['achat'].toDouble()),
    ]),
  );
  return "achat-produits-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

Future<String> _achatFacture(
  Sheet sheetObject,
  startDate,
  endDate,
  fournisseurId,
) async {
  List<Map<String, dynamic>> data = await cumulAchatFacturePeriode(
    startDate,
    endDate,
    fournisseurId,
  );
  sheetObject.appendRow([
    TextCellValue("Numéro"),
    TextCellValue("Date"),
    TextCellValue("Fournisseur"),
    TextCellValue("Remise"),
    TextCellValue("Montant"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(data[index]['document_num'].toString()),
      TextCellValue(
        DateFormat(
          'dd/MM/yyyy',
        ).format(DateTime.parse(data[index]['document_date'])),
      ),
      TextCellValue(data[index]['fournisseur'].toString()),
      DoubleCellValue(data[index]['montant_remise'].toDouble()),
      DoubleCellValue(data[index]['montant_net'].toDouble()),
    ]),
  );
  return "facture-fournisseur-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

Future<String> _regleFournisseurs(
  Sheet sheetObject,
  startDate,
  endDate,
  fournisseurId,
) async {
  List<Map<String, dynamic>> data = await reglementFournisseurCumul(
    fournisseurId,
    startDate,
    endDate,
  );
  sheetObject.appendRow([
    TextCellValue("Numéro"),
    TextCellValue("Date"),
    TextCellValue("Fournisseur"),
    TextCellValue("Caisse"),
    TextCellValue("Paiement"),
    TextCellValue("Montant"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(data[index]['reglement_num'].toString()),
      TextCellValue(
        DateFormat(
          'dd/MM/yyyy',
        ).format(DateTime.parse(data[index]['reglement_date'])),
      ),
      TextCellValue(data[index]['fournisseur'].toString()),
      TextCellValue(data[index]['caisse'].toString()),
      TextCellValue(data[index]['modePay'].toString()),
      DoubleCellValue(data[index]['montant'].toDouble()),
    ]),
  );
  return "reglement-fournisseur-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}
Future<String> _creditDettes(
  Sheet sheetObject,
) async {
  List<Map<String, dynamic>> data = await detteFournisseur(
  );
  sheetObject.appendRow([
    TextCellValue("Fournisseur"),
    TextCellValue("Contact"),
    TextCellValue("Achat"),
    TextCellValue("Retour"),
    TextCellValue("Reglement"),
    TextCellValue("Solde"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(data[index]['denomination'].toString()),
      TextCellValue(data[index]['phone_mobil'].toString()),
      DoubleCellValue(data[index]['s_achat'].toDouble()),
      DoubleCellValue(data[index]['s_retour'].toDouble()),
      DoubleCellValue(data[index]['t_pay'].toDouble()),
      DoubleCellValue(data[index]['solde'].toDouble()),
    ]),
  );
  return "dette-fournisseur-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

