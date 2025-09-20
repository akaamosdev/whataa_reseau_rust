import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/ventes/exports/header.dart';
import 'package:whataa/views/ventes/exports/request_function.dart';

class ListFactureImpayer extends StatelessWidget {
  final String startDate, endDate,clientId;
  const ListFactureImpayer({super.key, required this.startDate, required this.endDate,required this.clientId});

  Future<Uint8List> _generatePdf() async {
    pw.Widget head = await heardeDoc();
    final pdf = pw.Document();
    final oCcy = NumberFormat("#,###.##", "fr");
    List<Map<String, dynamic>> document = await cumulSaleByFactureImpayerPeriode(
      startDate,
      endDate,clientId
    );
    final t_vente = document.fold(0.0, (prev, next) => prev + next['montant_net']);
    final t_pay = document.fold(0.0, (prev, next) => prev + next['pay']);
    final t_reste = document.fold(0.0, (prev, next) => prev + next['reste']);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            head,
            titleDocument('Cumul des factures Impayés du',startDate, endDate),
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
                    headerTable("Client", posi: false),
                    headerTable("Montant", posi: true),
                    headerTable("Payé", posi: true),
                    headerTable("Reste", posi: true),
                  ],
                ),
                ...List.generate(document.length, (index) {
                  var doc = document[index];
                  return pw.TableRow(
                    children: [
                      headerTable(doc['document_num']),
                      headerTable(DateFormat('dd/MM/yyyy').format(DateTime.parse(doc['document_date']))),
                      headerTable(doc['client']),
                      headerTable(oCcy.format(doc['montant_net']), posi: true),
                      headerTable(oCcy.format(doc['pay']), posi: true),
                      headerTable(oCcy.format(doc['reste']), posi: true),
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
                    headerTable(oCcy.format(t_vente), posi: true),
                    headerTable(oCcy.format(t_pay), posi: true),
                    headerTable(oCcy.format(t_reste), posi: true),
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
