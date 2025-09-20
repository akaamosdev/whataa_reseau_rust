import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/achats/editions/export/request_achat_export.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class AchatFacturePdf extends StatelessWidget {
  final String startDate, endDate,fournisseurId;
  const AchatFacturePdf({super.key, required this.startDate, required this.endDate,required this.fournisseurId});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await cumulAchatFacturePeriode(
      startDate,
      endDate,fournisseurId
    );
    final t_achat = document.fold(0.0, (prev, next) => prev + next['montant_net']);
    final t_montant_remise = document.fold(0.0, (prev, next) => prev + next['montant_remise']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument("Cumul des achats par facture du ",startDate,endDate),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black),
              
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.deepOrange100,
                  ),
                  children: [
                    headerTable("Numero"),
                    headerTable("Date"),
                    headerTable("Fournisseur", posi: false),
                    headerTable("Remise", posi: true),
                    headerTable("Montant", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(doc['document_num']),
                      headerTable(DateFormat('dd/MM/yyyy').format(DateTime.parse(doc['document_date']))),
                      headerTable(doc['fournisseur']),
                      headerTable(oCcy.format(doc['montant_remise']), posi: true),
                      headerTable(oCcy.format(doc['montant_net']), posi: true),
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
                    headerTable(oCcy.format(t_montant_remise), posi: true),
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
