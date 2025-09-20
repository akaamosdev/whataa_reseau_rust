import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfStockIndexPage extends StatefulWidget {
  final String documentId;
  const PdfStockIndexPage({super.key, required this.documentId});

  @override
  State<PdfStockIndexPage> createState() => _PdfStockIndexPageState();
}

class _PdfStockIndexPageState extends State<PdfStockIndexPage> {
  Map<String, dynamic>? document;
  String typeDocument = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny;
  String logo = "";
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var lign = await ligneDocumentById(documentId: widget.documentId);
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);

    var doc = await documentStockById(documentId: widget.documentId);
    String type = "";
    switch (doc['type_doc']) {
      case 31:
        type = "Entrée de stock";
        break;
      case 32:
        type = "Sortir de stock";
        break;
      case 33:
        type = "Retour client";
        break;
      default:
    }
    setState(() {
      document = doc;
      lignes = lign;
      compagny = compa;
      logo = compagny!['logo'];
      typeDocument = type;
    });
  }

  @override
  void initState() {
    loadData();
    super.initState();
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

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);
    final font = await PdfGoogleFonts.nunitoExtraLight();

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
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.SizedBox(
                        height: 50,
                        child: pw.Image(
                          pw.MemoryImage(File(logo).readAsBytesSync()),
                        ),
                      ),
                      pw.SizedBox(
                        child: pw.Column(
                          children: [
                            pw.Text(
                              'Fait le, ${dateFormatter.format(DateTime.parse(document!['document_date'].toString()))}',
                            ),
                            /*  pw.Text("Bon de commande"), */
                            // pw.Text(" N°: 20240001"),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        decoration: const pw.BoxDecoration(
                          // border: pw.Border.all(color: PdfColor(0.1, 0.2, 0.3))
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              "${compagny!['denomination']} ".toUpperCase(),
                              style: pw.TextStyle(
                                fontSize: 14,
                                decoration: pw.TextDecoration.underline,
                                color: PdfColors.blue,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              "${compagny!['address_mail']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.Text(
                              "Tél: ${compagny!['phone_mobil']} / ${compagny!['phone_fix']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.Text(
                              "RCCM: ${compagny!['nb_commerce']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.Text(
                              "N°CC : ${compagny!['nb_contribuable']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Row(
                    children: [
                      pw.Container(
                        child: pw.Row(
                          children: [
                            pw.Text(
                              "$typeDocument N°: ".toUpperCase(),
                              style: const pw.TextStyle(fontSize: 14),
                            ),
                            pw.Text(
                              "${document!['document_num']}",
                              style: const pw.TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.black),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.deepOrange100,
                        ),
                        children: [
                          pw.Container(
                            width: 100,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text('Ref'),
                            ),
                          ),
                          pw.Container(
                            width: 200,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text('Désignation'),
                            ),
                          ),
                          pw.Container(
                            width: 40,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'U',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 40,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Qté',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 40,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'P.U',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Rse',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 70,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Montant HT',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                        ],
                      ),
                      ...List.generate(
                        lignes!.length,
                        (index) => pw.TableRow(
                          //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].codeBar!,
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.left,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].article!,
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.left,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].unite ?? "",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].qty!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].priceSeller),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].montantRemise!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].total!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Align(
                    alignment: pw.Alignment.bottomRight,
                    child: pw.Container(
                      width: double.infinity,
                      child: pw.Table(
                        border: pw.TableBorder.all(),
                        children: [
                          pw.TableRow(
                            children: [
                              pw.Container(
                                width: 13,
                                child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text(
                                    'Quantité total : ${oCcy.format(document!['qte_stock'])}',
                                    textAlign: pw.TextAlign.left,
                                    style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
        footer: _buildFooter,
      ),
    );
    return pdf.save();
  }

  // Define a function to create the footer element
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Container(
          alignment: pw.Alignment.center,
          child: pw.Text('''
        Email : ${compagny!['address_mail']} - Tél:  ${compagny!['phone_fix']} / ${compagny!['phone_mobil']} 
        Siège Social:  ${compagny!['address_phy']} - RCCM : ${compagny!['nb_contribuable']} - N°CC : ${compagny!['nb_commerce']} 
''', style: const pw.TextStyle(fontSize: 10)),
        ),
      ],
    );
  }
}
