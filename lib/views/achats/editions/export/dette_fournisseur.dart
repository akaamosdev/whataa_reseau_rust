import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/achats/editions/export/request_achat_export.dart';
import 'package:whataa/views/ventes/exports/header.dart';
import 'package:whataa/views/ventes/exports/request_function.dart';

class DetteFournisseurPdf extends StatelessWidget {
  final String startDate, endDate;
  const DetteFournisseurPdf({required this.startDate, required this.endDate});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await detteFournisseur(
    );
    final t_vente = document.fold(0.0, (prev, next) => prev + next['solde']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            pw.Text("DETTES FOURNISSEURS",style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Fournisseur"),
                    headerTable("Contact"),
                    headerTable("Achat", posi: true),
                    headerTable("Retour", posi: true),
                    headerTable("Réglement", posi: true),
                    headerTable("Solde", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(doc['denomination']),
                      headerTable(doc['phone_mobil']),
                      headerTable(oCcy.format(doc['s_achat']),posi: true),
                      headerTable(oCcy.format(doc['s_retour']),posi: true),
                      headerTable(oCcy.format(doc['t_pay']), posi: true),
                      headerTable(oCcy.format(doc['solde']), posi: true),
                    ],
                  );
                }),
                /* pw.TableRow(
                   decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Total "),
                    pw.SizedBox(),
                    headerTable(oCcy.format(t_vente), posi: true),
                    headerTable(oCcy.format(t_marge), posi: true),
                  ],
                ), */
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
