import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:whataa/views/ventes/exports/header.dart';
import 'package:whataa/views/ventes/exports/request_function.dart';

class ListDataPdf extends StatefulWidget {
  String startDate, endDate;
  ListDataPdf({super.key, required this.startDate, required this.endDate});

  @override
  State<ListDataPdf> createState() => _ListDataPdfState();
}

class _ListDataPdfState extends State<ListDataPdf> {
  String logo = "", devise = '';
  final oCcy = NumberFormat("#,###.##", "fr");
  DateTime selectedDate = DateTime.now();
  List<Map<String, dynamic>> document = [];
  void loadData() async {
    var docs = await cumulSaleByPeriode(widget.startDate, widget.endDate);
    setState(() {
      document = docs;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 1.5,
          child: PdfPreview(build: (format) => _generatePdf(format, "title")),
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

  pw.Container headerTable(String titre, {bool posi = false}) {
    return pw.Container(
      child: pw.Padding(
        padding: const pw.EdgeInsets.all(3),
        child: pw.Text(
          titre,
          textAlign: posi ? pw.TextAlign.end : pw.TextAlign.left,
        ),
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);
    pw.Widget head = await heardeDoc();
    final t_vente = document.fold(0.0, (prev, next) => prev + next['sum_mont']);
    final t_remise = document.fold(0.0, (prev, next) => prev + next['remise']);
    final t_marge = document.fold(0.0, (prev, next) => prev + next['marge']);
    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20,
        ), // Adjust margins as needed
        pageFormat: format,
        build:
            (pw.Context context) => [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.start,
                children: <pw.Widget>[
                  head,
                  titleDocument("Cumul des ventes du ",widget.startDate,widget.endDate),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.black),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.deepOrange100,
                        ),
                        children: [
                          headerTable("Date"),
                          headerTable("Cumul Vente", posi: true),
                          headerTable("Cumul Remise", posi: true),
                          headerTable("Cumul Marge", posi: true),
                        ],
                      ),
                      ...List.generate(document.length, (index) {
                        var doc = document[index];
                        return pw.TableRow(
                          children: [
                            headerTable(dateFrenchFormat(doc['document_date'])),
                            headerTable(
                              oCcy.format(doc['sum_mont']),
                              posi: true,
                            ),
                            headerTable(oCcy.format(doc['remise']), posi: true),
                            headerTable(oCcy.format(doc['marge']), posi: true),
                          ],
                        );
                      }),
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.deepOrange300,
                        ),
                        children: [
                          headerTable("Total "),
                          headerTable(oCcy.format(t_vente), posi: true),
                          headerTable(oCcy.format(t_remise), posi: true),
                          headerTable(oCcy.format(t_marge), posi: true),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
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
}
