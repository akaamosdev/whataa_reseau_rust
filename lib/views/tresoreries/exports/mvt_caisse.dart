import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/views/tresoreries/function_sql.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class MvtCaissePdf extends StatelessWidget {
  final String startDate, endDate,caisseId;
  const MvtCaissePdf({super.key, required this.startDate, required this.endDate,required this.caisseId});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await mvtCaisses(
      startDate,
      endDate,caisseId
    );
   // print(document);
    final tDebit = document.fold(0.0, (prev, next) => prev + fortoDouble(next['debit'].toString()));
    final tCredit = document.fold(0.0, (prev, next) => prev + fortoDouble(next['credit'].toString()));
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Mouvement de caisse du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Date"),
                    headerTable("Libéllé", posi: false),
                    headerTable("Débit", posi: true),
                    headerTable("Crédit", posi: true),
                    headerTable("Solde", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(DateFormat('dd/MM/yyyy').format(DateTime.parse(doc['date_mvt']))),
                      headerTable(doc['label']),
                      headerTable(oCcy.format(fortoDouble(doc['debit'])), posi: true),
                      headerTable(oCcy.format(fortoDouble(doc['credit'])), posi: true),
                      headerTable(oCcy.format(fortoDouble(doc['solde_pro'])), posi: true),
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
                    headerTable(oCcy.format(tDebit), posi: true),
                    headerTable(oCcy.format(tCredit), posi: true),
                    headerTable(oCcy.format(tCredit-tDebit), posi: true),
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
