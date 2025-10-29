import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/function_helpers/convertToNumber.dart';
import 'package:whataa/models/compagny.dart';
import 'package:whataa/models/document.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:spelling_number/spelling_number.dart';

class PdfDocumentVentePage extends StatefulWidget {
  String documentId;
  PdfDocumentVentePage({super.key, required this.documentId});

  @override
  State<PdfDocumentVentePage> createState() => _PdfDocumentVentePageState();
}

class _PdfDocumentVentePageState extends State<PdfDocumentVentePage> {
  Map<String, dynamic>? document;
  String typeDocument = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny;
  String logo = "", devise = "";
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var lign = await ligneDocumentById(documentId: widget.documentId);
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);

    var docs = await documentClientById(documentId: id);
                 var doc=docs[0];
    String type = "";
    switch (doc['type_doc']) {
      case 21:
        type = "facture proforma";
        break;
      case 22:
        type = "Bon de sortie";
        break;
      case 23:
        type = "Retour client";
        break;
      case 2:
        type = "Facture";
        break;
      default:
    }
    setState(() {
      document = doc;
      lignes = lign;
      compagny = compa;
      devise = compagny!['capital_so'];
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

  pw.Text textGras(String textC) {
    return pw.Text(
      textC.toUpperCase(),
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
    );
  }

  pw.Text textGrasRed(String textC) {
    return pw.Text(
      textC.toUpperCase(),
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
        color: PdfColors.red,
      ),
    );
  }

  pw.Widget ligneExists(double value, String titre) {
    return value != 0
        ? pw.Column(
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                textGras(titre),
                textGras('${oCcy.format(document!['montant_remise'])} $devise'),
              ],
            ),
            pw.Divider(color: PdfColors.black, indent: 0.5),
          ],
        )
        : pw.Text('');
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
                      pw.Container(
                        width: 120,
                        padding: pw.EdgeInsets.symmetric(
                          vertical: 3,
                          horizontal: 5,
                        ),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColor(0.1, 0.2, 0.3)),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          mainAxisAlignment: pw.MainAxisAlignment.start,
                          children: [
                            pw.Text(
                              document!['denomination']
                                  .toString()
                                  .toUpperCase(),
                              style: pw.TextStyle(
                                fontSize: 11,
                                decoration: pw.TextDecoration.underline,
                                color: PdfColors.blue,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              "${document!['address_mail']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.Text(
                              "Cel: ${document!['phone_mobil']}",
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.Text(
                              "${document!['address_phy']}",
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
                            width: 35,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Unité',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 35,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Qté',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'P.U',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 45,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Remise',
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 65,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                'Total',
                                textAlign: pw.TextAlign.center,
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
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].codeBar!,
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.left,
                              ),
                            ),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].article!,
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.left,
                              ),
                            ),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                lignes![index].unite ?? "",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].qty!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].priceSeller!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(3),
                              child: pw.Text(
                                oCcy.format(lignes![index].montantRemise!),
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                            pw.Container(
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
                  pw.SizedBox(height: 20),
                  pw.Align(
                    alignment: pw.Alignment.bottomRight,
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(3),
                      width: 176,
                      decoration: pw.BoxDecoration(),
                      child: pw.Column(
                        children: [
                          document!['montant_tva'] != 0
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGras("Montant HT : "),
                                      textGras(
                                        '${oCcy.format(document!['mont_ht'])} $devise',
                                      ),
                                    ],
                                  ),
                                  pw.Divider(
                                    color: PdfColors.black,
                                    indent: 0.5,
                                  ),
                                ],
                              )
                              : pw.Text(''),
                          document!['montant_tva'] != 0
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGras("Montant TVA : "),
                                      textGras(
                                        '${oCcy.format(document!['montant_tva'])} $devise',
                                      ),
                                    ],
                                  ),
                                  pw.Divider(
                                    color: PdfColors.black,
                                    indent: 0.5,
                                  ),
                                ],
                              )
                              : pw.Text(''),

                          document!['montant_airsi'] != 0
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGras("AIRSI : "),
                                      textGras(
                                        '${oCcy.format(document!['montant_airsi'])} $devise',
                                      ),
                                    ],
                                  ),
                                  pw.Divider(
                                    color: PdfColors.black,
                                    indent: 0.5,
                                  ),
                                ],
                              )
                              : pw.Text(''),

                          document!['montant_remise'] != 0
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGras("Remise : "),
                                      textGras(
                                        '${oCcy.format(document!['montant_remise'])} $devise',
                                      ),
                                    ],
                                  ),
                                  pw.Divider(
                                    color: PdfColors.black,
                                    indent: 0.5,
                                  ),
                                ],
                              )
                              : pw.Text(''),

                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              textGras("Net A Payer : "),
                              textGras(
                                '${oCcy.format(document!['mont_ht'])} $devise',
                              ),
                            ],
                          ),
                          pw.Divider(color: PdfColors.black, indent: 0.5),
                          document!['reste'] != 0 &&
                                  (document!['type_doc'] == 1 ||
                                      document!['type_doc'] == 2)
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGrasRed("Payer : "),
                                      textGrasRed(
                                        '${oCcy.format(document!['montant_net'] - document!['reste'])} $devise',
                                      ),
                                    ],
                                  ),
                                ],
                              )
                              : pw.Text(''),
                          pw.SizedBox(height: 5),
                          document!['reste'] != 0 &&
                                  (document!['type_doc'] == 1 ||
                                      document!['type_doc'] == 2)
                              ? pw.Column(
                                children: [
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      textGrasRed("Reste à payer : "),
                                      textGrasRed(
                                        '${oCcy.format(document!['reste'])} $devise',
                                      ),
                                    ],
                                  ),
                                ],
                              )
                              : pw.Text(''),
                        ],
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 25),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Arrêté le présent $typeDocument à la somme de :',
                        ),
                        pw.Text(
                          '${SpellingNumber(lang: "fr").convert(document!['montant_net'].round()).toCapitalize()} $devise TTC',
                          style: pw.TextStyle(
                            color: PdfColors.red,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(10),
                          child: pw.Text("GERANT"),
                        ),
                      ],
                    ),
                  ),
                  document!['type_doc'] == 1 || document!['type_doc'] == 2
                      ? pw.Transform.rotate(
                        angle: 30 * 3.14 / 100,
                        child:
                            document!['reste'] != 0
                                ? pw.Container(
                                  padding: pw.EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 6,
                                  ),
                                  decoration: pw.BoxDecoration(
                                    border: pw.Border.all(color: PdfColors.red),
                                  ),
                                  child: pw.Text(
                                    'Non Payé'.toUpperCase(),
                                    style: pw.TextStyle(
                                      color: PdfColors.red,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                )
                                : pw.Container(
                                  padding: pw.EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: pw.BoxDecoration(
                                    border: pw.Border.all(
                                      color: PdfColors.green,
                                    ),
                                  ),
                                  child: pw.Text(
                                    'Payé'.toUpperCase(),
                                    style: pw.TextStyle(
                                      color: PdfColors.green,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                      )
                      : pw.Text(''),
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
