import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/clients/etats/header_page.dart';

class EtatMvtFournisseurPDF extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> mvtclient;
  final String titre;
  const EtatMvtFournisseurPDF({super.key, required this.mvtclient, required this.titre});

  @override
  State<EtatMvtFournisseurPDF> createState() => _EtatMvtFournisseurPDFState();
}

class _EtatMvtFournisseurPDFState extends State<EtatMvtFournisseurPDF> {
  Map<String, dynamic> compagny = {};
  String logo = "";
  final oCcy = NumberFormat("#,###.##", "fr");
  List<Map<String, dynamic>> mvtclients = [];

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    mvtclients = await widget.mvtclient;
    setState(() {
      compagny = compa;
      logo = compagny['logo'];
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
                  headerPage(logo, compagny),

                  pw.SizedBox(height: 10),
                  pw.Text(
                    widget.titre,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    textAlign: pw.TextAlign.center,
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
                            width: 60,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text('Date'),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Montant',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Reference',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Type',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Débit',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Crédit',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 60,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Solde',
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                        ],
                      ),
                      ...List.generate(
                        mvtclients.length,
                        (index) => pw.TableRow(
                          //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                mvtclients[index]["Date_Mvt"],
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.left,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(mvtclients[index]["montant"]),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                mvtclients[index]["Reference"].toString(),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                mvtclients[index]["type"].toString(),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(mvtclients[index]["debit"]),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(mvtclients[index]["credit"]),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(mvtclients[index]["solde"]),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
