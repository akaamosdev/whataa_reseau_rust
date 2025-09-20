import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:path_provider/path_provider.dart';
import 'package:whataa/controllers/constant_controller.dart';

class ExportService {
  static Future<void> exportToExcel(
    List<Map<String, dynamic>> data,
    String nameFile,
    BuildContext context,
    String titre
  ) async {
    final xls.Workbook workbook = xls.Workbook();
    final xls.Worksheet sheet = workbook.worksheets[0];


    int row = 2;
    sheet.getRangeByIndex(1,1,1,data[0].keys.length).setText(titre);
    sheet.getRangeByIndex(1,1,1,data[0].keys.length).cellStyle.bold;
    sheet.getRangeByIndex(1,1,1,data[0].keys.length).cellStyle.hAlign=xls.HAlignType.center;
    sheet.getRangeByIndex(1,1,1,data[0].keys.length).cellStyle.fontSize=16;

    // Fusionner les cellules pour centrer le titre
    sheet.getRangeByIndex(1, 1, 1, data[0].keys.length).merge();

    data.forEach((map) {
      int col = 1;
      map.forEach((key, value) {
        sheet.getRangeByIndex(row, col).setText(value.toString());
        col++;
      });
      row++;
    });

    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();


    final path = await getFolderPathFromUser();
    if (path != null) {
      final file = File('$path/$nameFile.xlsx');
      await file.writeAsBytes(bytes, flush: true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Données exportées avec succès")));
    }
  }

  static Future<void> exportToPDF(
    List<Map<String, dynamic>> data,
    String nameFile,
    BuildContext context,
    String titre
  ) async {
    final PdfDocument document = PdfDocument();

    // Ajouter une page au document
    final PdfPage page = document.pages.add();

    // Définir la police et le texte d'en-tête
    final PdfFont fontHeader = PdfStandardFont(
      PdfFontFamily.helvetica,
      16,
      style: PdfFontStyle.bold,
    );
    final PdfBrush brushHeader = PdfBrushes.black;

    // Ajouter du texte d'en-tête au début du document
    page.graphics.drawString(
      titre, // Texte d'en-tête
      fontHeader,
      bounds: Rect.fromLTWH(0, 0, page.size.width, 20),
      format: PdfStringFormat(
        alignment: PdfTextAlignment.center,
        lineAlignment: PdfVerticalAlignment.middle,
      ),
    );

    // Ajouter un espacement avant la table
    double topMargin = 60;

    // Créer la grille (table)
    final PdfGrid grid = PdfGrid();
    grid.columns.add(count: data[0].keys.length);
    for (var i = 0; i < data[0].keys.length; i++) {
      grid.columns[i].width = 100;
    }
    grid.headers.add(1);

    // Style des en-têtes de la grille
    final PdfGridRow header = grid.headers[0];
    int col = 0;
    data[0].keys.forEach((key) {
      header.cells[col].value = key;
      header.cells[col].style = PdfGridCellStyle(
        backgroundBrush: PdfBrushes.lightGray,
        format: PdfStringFormat(
          alignment: PdfTextAlignment.center,
          lineAlignment: PdfVerticalAlignment.middle,
        ),
        font: PdfStandardFont(
          PdfFontFamily.helvetica,
          12,
          style: PdfFontStyle.bold,
        ),
      );
      col++;
    });

    // Style des données de la grille
    data.forEach((map) {
      final PdfGridRow row = grid.rows.add();
      int col = 0;

      // Ajouter les valeurs dans les cellules
      map.forEach((key, value) {
        row.cells[col].value =
            value != null ? value.toString() : ''; // Gérer les valeurs nulles
        row.cells[col].style = PdfGridCellStyle(
          format: PdfStringFormat(
            alignment: PdfTextAlignment.center,
            lineAlignment: PdfVerticalAlignment.middle,
          ),
          font: PdfStandardFont(PdfFontFamily.helvetica, 10),
        );
        col++;
      });
    });

    // Dessiner la grille sous l'en-tête avec un espacement
    grid.draw(
      page: page,
      bounds: Rect.fromLTWH(
        0,
        40,
        page.size.width,
        page.size.height - 20,
      ),
    );

    // Sauvegarder le fichier
    final List<int> bytes = document.saveSync();
    document.dispose();

    // Demander le chemin du dossier
    final path = await getFolderPathFromUser();
    if (path != null) {
      final file = File('$path/$nameFile.pdf');
      await file.writeAsBytes(bytes, flush: true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Données exportées avec succès")));
    }
  }
}
