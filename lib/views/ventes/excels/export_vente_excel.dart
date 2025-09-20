import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/reglement.dart' show reglementClientEdition;
import 'package:whataa/views/ventes/exports/request_function.dart';

void venteExcel(
  int step,
  BuildContext context,
  String startDate,
  String endDate,
  String clientId,
) async {
  // Create Excel workbook
  var excel = Excel.createExcel();
  var titleDoc = "";
  // Add a sheet
  Sheet sheetObject = excel['Sheet1'];
  switch (step) {
    case 0:
      titleDoc = await cumulVente(sheetObject, startDate, endDate);
      break;
    case 1:
      titleDoc = await venteByProduct(sheetObject, startDate, endDate);
      break;
    case 2:
      titleDoc = await venteFacture(sheetObject, startDate, endDate, clientId);
      break;
    case 3:
      titleDoc = await _regleClients(sheetObject, startDate, endDate, clientId);
      break;
    case 4:
      titleDoc = await _creditClients(sheetObject);
      break;
    default:
  }

  await writeFileExcel(excel, "$titleDoc.xlsx");
  msgScalfold(context, "Document enregistré avec succès");
}

Future<String> cumulVente(Sheet sheetObject, startDate, endDate) async {
  List<Map<String, dynamic>> data = await cumulSaleByPeriode(
    startDate,
    endDate,
  );
  sheetObject.appendRow([
    TextCellValue("Date"),
    TextCellValue("Vente"),
    TextCellValue("Remise"),
    TextCellValue("Marge"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(
        DateFormat(
          'dd/MM/yyyy',
        ).format(DateTime.parse(data[index]['document_date'])),
      ),
      DoubleCellValue(data[index]['sum_mont'].toDouble()),
      DoubleCellValue(data[index]['remise'].toDouble()),
      DoubleCellValue(data[index]['marge'].toDouble()),
    ]),
  );
  return "Cumul-vente-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

Future<String> venteByProduct(Sheet sheetObject, startDate, endDate) async {
  List<Map<String, dynamic>> data = await cumulSaleByProductPeriode(
    startDate,
    endDate,
  );
  sheetObject.appendRow([
    TextCellValue("Code barre"),
    TextCellValue("Désignation"),
    TextCellValue("Quantité"),
    TextCellValue("Vente"),
    TextCellValue("Remise"),
    TextCellValue("Marge"),
  ]);
  List.generate(
    data.length,
    (index) => sheetObject.appendRow([
      TextCellValue(data[index]['code_bar'].toString()),
      TextCellValue(data[index]['name'].toString()),
      DoubleCellValue(data[index]['sum_qte'].toDouble()),
      DoubleCellValue(data[index]['vente'].toDouble()),
      DoubleCellValue(data[index]['sum_remise'].toDouble()),
      DoubleCellValue(data[index]['marge'].toDouble()),
    ]),
  );
  return "vente-produits-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

Future<String> venteFacture(
  Sheet sheetObject,
  startDate,
  endDate,
  clientId,
) async {
  List<Map<String, dynamic>> data = await cumulSaleByFacturePeriode(
    startDate,
    endDate,
    clientId,
  );
  sheetObject.appendRow([
    TextCellValue("Numéro"),
    TextCellValue("Date"),
    TextCellValue("Client"),
    TextCellValue("Montant"),
    TextCellValue("Remise"),
    TextCellValue("Marge"),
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
      TextCellValue(data[index]['client'].toString()),
      DoubleCellValue(data[index]['montant_net'].toDouble()),
      DoubleCellValue(data[index]['remise'].toDouble()),
      DoubleCellValue(data[index]['marge'].toDouble()),
    ]),
  );
  return "facture-client-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}

Future<String> _regleClients(
  Sheet sheetObject,
  startDate,
  endDate,
  clientId,
) async {
  List<Map<String, dynamic>> data = await reglementClientEdition(
    clientId,
    startDate,
    endDate,
  );
  sheetObject.appendRow([
    TextCellValue("Numéro"),
    TextCellValue("Date"),
    TextCellValue("Client"),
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
      TextCellValue(data[index]['client'].toString()),
      TextCellValue(data[index]['caisse'].toString()),
      TextCellValue(data[index]['modePay'].toString()),
      DoubleCellValue(data[index]['montant'].toDouble()),
    ]),
  );
  return "reglement-client-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}
Future<String> _creditClients(
  Sheet sheetObject,
) async {
  List<Map<String, dynamic>> data = await cumulCreanceClient(
  );
  sheetObject.appendRow([
    TextCellValue("Client"),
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
      DoubleCellValue(data[index]['s_vente'].toDouble()),
      DoubleCellValue(data[index]['s_retour'].toDouble()),
      DoubleCellValue(data[index]['t_pay'].toDouble()),
      DoubleCellValue(data[index]['solde'].toDouble()),
    ]),
  );
  return "credit-client-${DateFormat("yyyy-MM-dd-HH-mm-ss").format(DateTime.now())}";
}
