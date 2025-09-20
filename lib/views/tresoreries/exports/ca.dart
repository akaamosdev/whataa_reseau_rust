import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/tresoreries/function_sql.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class CAPeriode extends StatelessWidget {
  final String startDate, endDate;
  const CAPeriode({super.key, required this.startDate, required this.endDate});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await cumulCA(
      startDate,
      endDate
    );
    final tAchat = document.fold(0.0, (prev, next) => prev + next['s_achat']);
    final tVente = document.fold(0.0, (prev, next) => prev + next['s_vente']);
    final tDepense = document.fold(0.0, (prev, next) => prev + next['s_depense']);
    final tMarge = document.fold(0.0, (prev, next) => prev + next['marge']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Cumul du chiffres d'affaire du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Date"),
                    headerTable("Achat", posi: true),
                    headerTable("Vente", posi: true),
                    headerTable("Dépense", posi: true),
                    headerTable("Marge", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(DateFormat('dd/MM/yyyy').format(DateTime.parse(doc['date_mvt']))),
                      headerTable(oCcy.format(doc['s_achat']), posi: true),
                      headerTable(oCcy.format(doc['s_vente']), posi: true),
                      headerTable(oCcy.format(doc['s_depense']), posi: true),
                      headerTable(oCcy.format(doc['marge']), posi: true),
                    ],
                  );
                }),
                pw.TableRow(
                   decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Total "),
                    headerTable(oCcy.format(tAchat), posi: true),
                    headerTable(oCcy.format(tVente), posi: true),
                    headerTable(oCcy.format(tDepense), posi: true),
                    headerTable(oCcy.format(tMarge), posi: true),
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
