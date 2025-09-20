import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/ventes/exports/header.dart';
import 'package:whataa/views/ventes/exports/request_function.dart';

class PdfPreviewScreen extends StatelessWidget {
  final String startDate, endDate;
  const PdfPreviewScreen({required this.startDate, required this.endDate});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await cumulSaleByProductPeriode(
      startDate,
      endDate,
    );
    final t_qte = document.fold(0.0, (prev, next) => prev + next['sum_qte']);
    final t_vente = document.fold(0.0, (prev, next) => prev + next['vente']);
    final t_marge = document.fold(0.0, (prev, next) => prev + next['marge']);
    final t_remise = document.fold(0.0, (prev, next) => prev + next['sum_remise']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Cumul des ventes par produit du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Code barre"),
                    headerTable("Désignation"),
                    headerTable("Qté", posi: true),
                    headerTable("Vente", posi: true),
                    headerTable("Remise", posi: true),
                    headerTable("Marge", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(doc['code_bar']),
                      headerTable(doc['name']),
                      headerTable(oCcy.format(doc['sum_qte']), posi: true),
                      headerTable(oCcy.format(doc['vente']), posi: true),
                      headerTable(oCcy.format(doc['sum_remise']), posi: true),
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
                    pw.SizedBox(),
                    headerTable(oCcy.format(t_qte), posi: true),
                    headerTable(oCcy.format(t_vente), posi: true),
                    headerTable(oCcy.format(t_remise), posi: true),
                    headerTable(oCcy.format(t_marge), posi: true),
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
