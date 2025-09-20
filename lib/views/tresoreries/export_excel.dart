  
  
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/views/tresoreries/function_sql.dart';

void exportCAExcel(BuildContext context,String startDate, String endDate) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await cumulCA(
      startDate,
      endDate
    );

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Date"),
      TextCellValue("Achat"),
      TextCellValue("Vente"),
      TextCellValue("Dépense"),
      TextCellValue("Marge"),
    ]);
    List.generate(
      arts.length,
      (index) => sheetObject.appendRow([
        TextCellValue(arts[index]['date_mvt'].toString()),
        DoubleCellValue(arts[index]['s_achat'].toDouble()),
        DoubleCellValue(arts[index]['s_vente'].toDouble()),
        DoubleCellValue(arts[index]['s_depense'].toDouble()),
        DoubleCellValue(arts[index]['marge'].toDouble()),
      ]),
    );

    writeFileExcel(
      excel,
      "chiffre-affaire-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx",
    );
    msgScalfold(context, "Document enregistré avec succès");
  }
  void exportMvtCaisseExcel(BuildContext context,String startDate, String endDate,String caisseId) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await mvtCaisses(
      startDate,
      endDate,caisseId
    );

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Date"),
      TextCellValue("Libéllé"),
      TextCellValue("Débit"),
      TextCellValue("Crédit"),
      TextCellValue("Solde"),
    ]);
    List.generate(
      arts.length,
      (index) => sheetObject.appendRow([
        TextCellValue(arts[index]['date_mvt'].toString()),
        TextCellValue(arts[index]['label'].toString()),
        DoubleCellValue(arts[index]['debit'].toDouble()),
        DoubleCellValue(arts[index]['credit'].toDouble()),
        DoubleCellValue(arts[index]['solde_pro'].toDouble()),
      ]),
    );

    writeFileExcel(
      excel,
      "mvt-caisse-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx",
    );
    msgScalfold(context, "Document enregistré avec succès");
  }
  //
  void exportMvtDepenseExcel(BuildContext context,String startDate, String endDate,String caisseId) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await mvtDepenses(
      startDate,
      endDate
    );

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Date"),
      TextCellValue("Type de dépense"),
      TextCellValue("Caisse"),
      TextCellValue("Montant"),
    ]);
    List.generate(
      arts.length,
      (index) => sheetObject.appendRow([
        TextCellValue(arts[index]['date_depense'].toString()),
        TextCellValue(arts[index]['type'].toString()),
        TextCellValue(arts[index]['cais'].toString()),
        DoubleCellValue(arts[index]['montant'].toDouble()),
      ]),
    );

    writeFileExcel(
      excel,
      "mvt-depense-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx",
    );
    msgScalfold(context, "Document enregistré avec succès");
  }