import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/achats/editions/export/request_achat_export.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class AchatBuyProductPdf extends StatelessWidget {
  final String startDate, endDate;
  const AchatBuyProductPdf({required this.startDate, required this.endDate});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await cumulBuyByProductPeriode(
      startDate,
      endDate,
    );
    final t_qte = document.fold(0.0, (prev, next) => prev + next['sum_qte']);
    final t_achat= document.fold(0.0, (prev, next) => prev + next['achat']);
    final t_remise = document.fold(0.0, (prev, next) => prev + next['sum_remise']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Cumul des achats par produit du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Code"),
                    headerTable("Désignation"),
                    headerTable("Qté", posi: true),
                    headerTable("Remise", posi: true),
                    headerTable("Achat", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(doc['code_bar']),
                      headerTable(doc['name']),
                      headerTable(oCcy.format(doc['sum_qte']), posi: true),
                      headerTable(oCcy.format(doc['sum_remise']), posi: true),
                      headerTable(oCcy.format(doc['achat']), posi: true),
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
                    headerTable(oCcy.format(t_qte), posi: true),
                    headerTable(oCcy.format(t_remise), posi: true),
                    headerTable(oCcy.format(t_achat), posi: true),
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
              "Page ${context.pageNumber} sur ${context.pagesCount}",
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
