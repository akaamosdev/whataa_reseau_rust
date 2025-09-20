import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/function_helpers/convertToNumber.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:spelling_number/spelling_number.dart';

class GenerateRecuPdfPage extends StatefulWidget {
  String reglementId;
  GenerateRecuPdfPage({super.key, required this.reglementId});

  @override
  State<GenerateRecuPdfPage> createState() => _GenerateRecuPdfPageState();
}

class _GenerateRecuPdfPageState extends State<GenerateRecuPdfPage> {
  Map<String, dynamic>? reglement;
  String typeDocument = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny;
  String logo = "", devise = "";
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);

    var regle = await constantById('reglements', widget.reglementId);
    String? type;
    setState(() {
      reglement = regle;
      compagny = compa;
      devise = compagny!['capital_so'];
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
          child: PdfPreview(
            canChangeOrientation: false,
            canChangePageFormat: false,
            build: (format) => _generatePdf(format, "title"),
          ),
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
    final PdfPageFormat a6 = PdfPageFormat.a6.landscape;
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);
    final font = await PdfGoogleFonts.nunitoExtraLight();

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20,
        ), // Adjust margins as needed
        pageFormat: PdfPageFormat.roll80,
        build:
            (pw.Context context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.start,
              children: <pw.Widget>[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Container(
                      decoration: pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.circular(5),
                      ),
                      height: 50,
                      width: 100,
                      child: pw.Image(
                        pw.MemoryImage(File(logo).readAsBytesSync()),
                        height: 50,
                      ),
                    ),

                    pw.SizedBox(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Row(
                            children: [
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 3,
                                  vertical: 3,
                                ),
                                child: pw.Text('Montant :'),
                              ),
                              pw.SizedBox(width: 10),
                              pw.Text(
                                "${oCcy.format(reglement!['montant'])} ${compagny!['capital_so']}",
                              ),
                            ],
                          ),
                          /*   pw.Text(
                          'Fait le, ${dateFormatter.format(DateTime.parse(reglement!['reglement_date'].toString()))}'), */
                          /*  pw.Text("Bon de commande"), */
                          // pw.Text(" N°: 20240001"),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.Center(
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 3,
                        ),
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.blue100,
                        ),
                        child: pw.Text('RECU N°:'),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Text("${reglement!['reglement_num']}"),
                    ],
                  ),
                ),

                pw.Container(
                  alignment: pw.Alignment.topLeft,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: double.infinity,
                        child: pw.Text(
                          'La sommes de : ${SpellingNumber(lang: "fr").convert(reglement!['montant'].round()).toCapitalize()} $devise',
                          style: const pw.TextStyle(
                            decoration: pw.TextDecoration.underline,
                            decorationColor: PdfColors.black,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.symmetric(vertical: 8),
                        width: double.infinity,
                        child: pw.Text(
                          'Pour : le réglèment de facture',
                          style: const pw.TextStyle(
                            decoration: pw.TextDecoration.underline,
                            decorationColor: PdfColors.black,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(vertical: 5),
                        width: double.infinity,
                        child: pw.Text(
                          'à : Abidjan',
                          style: const pw.TextStyle(
                            decoration: pw.TextDecoration.underline,
                            decorationColor: PdfColors.black,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(vertical: 5),
                        width: double.infinity,
                        child: pw.Text(
                          'le : ${dateFormatter.format(DateTime.parse(reglement!['reglement_date']))}',
                          style: const pw.TextStyle(
                            decoration: pw.TextDecoration.underline,
                            decorationColor: PdfColors.black,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.symmetric(vertical: 10),
                        child: pw.Text(
                          "GERANT",
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

        //footer: _buildFooter,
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
