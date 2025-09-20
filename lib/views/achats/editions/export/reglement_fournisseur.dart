import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whataa/views/achats/editions/export/request_achat_export.dart';
import 'package:whataa/views/ventes/exports/header.dart';

class ReglementFournisseurPdf extends StatefulWidget {
  String dateDebut, dateEnd, fournisseurId;
  ReglementFournisseurPdf({
    super.key,
    required this.dateDebut,
    required this.dateEnd,
    required this.fournisseurId,
  });

  @override
  State<ReglementFournisseurPdf> createState() => _ReglementFournisseurPdfState();
}

class _ReglementFournisseurPdfState extends State<ReglementFournisseurPdf> {
  late List<Map<String, dynamic>> reglements = [];
  String typereglements = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny;
  String logo = "";
  final oCcy = NumberFormat("#,###.##", "fr");
  double total = 0;

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  DateTime selectedDate = DateTime.now();
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    var regle = await reglementFournisseurCumul(widget.fournisseurId,widget.dateDebut,widget.dateEnd);
    double sumTotal = regle
        .map((reglement) => reglement['montant'] ?? 0)
        .fold(0, (previous, current) => previous + current);
    setState(() {
      total = sumTotal;
      reglements.addAll(regle);
      compagny = compa;
      logo = compagny!['logo'];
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
        child: Icon(Icons.chevron_left),
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);
    final font = await PdfGoogleFonts.nunitoExtraLight();

    pdf.addPage(
      pw.MultiPage(
        margin: pw.EdgeInsets.fromLTRB(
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
                              'Fait le, ${dateFormatter.format(selectedDate)}',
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
                              style: const pw.TextStyle(fontSize: 14),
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
                  titleDocument(
                    "Cumul des reglement par fournisseur du ",
                    widget.dateDebut,
                    widget.dateEnd,
                  ),
                  pw.SizedBox(
                    child: pw.Column(
                      children: [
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
                                  width: 40,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text('Numéro'),
                                  ),
                                ),
                                pw.Container(
                                  width: 40,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      'Date',
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                ),
                                pw.Container(
                                  width: 60,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      'Fournisseur',
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                ),
                                pw.Container(
                                  width: 45,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      'Caisse',
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                ),
                                pw.Container(
                                  width: 70,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      'Paiement',
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                ),
                                pw.Container(
                                  width: 70,
                                  child: pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      'Montant',
                                      textAlign: pw.TextAlign.right,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ...List.generate(reglements.length, (index) {
                              return pw.TableRow(
                                //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                                children: [
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      reglements[index]['reglement_num'],
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      reglements[index]['reglement_date'],
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      '${reglements[index]['fournisseur']}',
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      '${reglements[index]['caisse']}',
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      '${reglements[index]['modePay']}',
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.center,
                                    ),
                                  ),
                                  pw.Padding(
                                    padding: pw.EdgeInsets.all(3),
                                    child: pw.Text(
                                      oCcy.format(reglements[index]['montant']),
                                      style: pw.TextStyle(fontSize: 10),
                                      textAlign: pw.TextAlign.right,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                        pw.Align(
                          alignment: pw.Alignment.bottomRight,
                          child: pw.Container(
                            width: 175,
                            child: pw.Table(
                              border: pw.TableBorder.all(),
                              children: [
                                pw.TableRow(
                                  children: [
                                    pw.Container(
                                      width: 105,
                                      child: pw.Padding(
                                        padding: pw.EdgeInsets.all(3),
                                        child: pw.Text(
                                          'Montatnt HT',
                                          textAlign: pw.TextAlign.right,
                                          style: pw.TextStyle(
                                            fontWeight: pw.FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ),
                                    pw.Container(
                                      width: 95,
                                      child: pw.Padding(
                                        padding: pw.EdgeInsets.all(3),
                                        child: pw.Text(
                                          oCcy.format(total),
                                          textAlign: pw.TextAlign.right,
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
''', style: pw.TextStyle(fontSize: 10)),
        ),
      ],
    );
  }
}
