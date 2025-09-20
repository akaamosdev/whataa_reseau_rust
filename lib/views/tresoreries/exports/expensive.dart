import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/views/tresoreries/function_sql.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class MvtDepensePdf extends StatelessWidget {
  final String startDate, endDate;
  const MvtDepensePdf({super.key, required this.startDate, required this.endDate});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await mvtDepenses(
      startDate,
      endDate
    );
   // print(document);
    final tMontant = document.fold(0.0, (prev, next) => prev + double.parse(next['montant'].toString()));
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Cumul des dépenses du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Date"),
                    headerTable("Type de dépense"),
                    headerTable("Caisse"),
                    headerTable("Montant", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(DateFormat('dd/MM/yyyy').format(DateTime.parse(doc['date_depense']))),
                      headerTable(doc['type']),
                      headerTable(doc['cais']),
                      headerTable(oCcy.format(fortoDouble(doc['montant'])), posi: true),
                    ],
                  );
                }),
                pw.TableRow(
                   decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Total "),
                    pw.SizedBox(),
                    pw.SizedBox(),
                    headerTable(oCcy.format(tMontant), posi: true),
                  ],
                ),
              ],
            ),
            
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: pw.EdgeInsets.only(top: 10),
            child: pw.Text(
              "Page ${context.pageNumber} / ${context.pagesCount}",
              style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 1.5,
          child: PdfPreview(build: (format) => _generatePdf()),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pop();
        },
        child: const Icon(Icons.chevron_left),
      ),
    );
  }
}
