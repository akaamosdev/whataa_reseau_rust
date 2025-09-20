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

class RecuClientPdfPage extends StatefulWidget {
  String reglementId;
  RecuClientPdfPage({super.key, required this.reglementId});

  @override
  State<RecuClientPdfPage> createState() => _RecuClientPdfPageState();
}

class _RecuClientPdfPageState extends State<RecuClientPdfPage> {
  Map<String, dynamic>? reglement;
  String typeDocument = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny, client;
  String logo = "", devise = "";
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    var regle = await constantById('reglements', widget.reglementId);
    var clien = await constantById('clients', regle['client_id']);

    String? type;
    setState(() {
      reglement = regle;
      compagny = compa;
      devise = compagny!['capital_so'];
      logo = compagny!['logo'];
      client = clien;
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
          width: MediaQuery.of(context).size.width / 2.5,
          child: PdfPreview(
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
            10, 10, 10, 10), // Adjust margins as needed
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: <pw.Widget>[
            pw.SizedBox(
                height: 40,
                child: pw.Image(pw.MemoryImage(File(logo).readAsBytesSync()))),
            pw.Text(compagny!['denomination'].toString().toUpperCase(),
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(
                'Tél : ${compagny!['phone_mobil'].toString().toUpperCase()}',
                style: pw.TextStyle()),
            pw.Text(
                'Client : ${client!['denomination'].toString().toUpperCase()}',
                style: pw.TextStyle()),
            pw.Text("Reçu N° : ${reglement!['reglement_num']}"),
            pw.Text("Montant : ${oCcy.format(reglement!['montant'])} $devise"),
            pw.Container(
                alignment: pw.Alignment.topLeft,
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: double.infinity,
                        child: pw.Text(
                            ' ${SpellingNumber(lang: "fr").convert(reglement!['montant'].round()).toCapitalize()} $devise',
                            style: pw.TextStyle(
                              decoration: pw.TextDecoration.underline,
                              decorationColor: PdfColors.black,
                              color: PdfColors.black,
                            ),
                            textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.only(top: 5),
                        width: double.infinity,
                        child: pw.Text(
                            'le : ${dateFormatter.format(DateTime.parse(reglement!['reglement_date']))}',
                            style: const pw.TextStyle(
                              decoration: pw.TextDecoration.underline,
                              decorationColor: PdfColors.black,
                              color: PdfColors.black,
                            ),
                            textAlign: pw.TextAlign.center),
                      ),
                    ])),
            pw.Text("GERANT", textAlign: pw.TextAlign.center),
          ],
        ),

        //footer: _buildFooter,
      ),
    );
    return pdf.save();
  }

  // Define a function to create the footer element
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Column(children: [
      pw.Divider(),
      pw.Container(
        alignment: pw.Alignment.center,
        child: pw.Text(
          '''
        Email : ${compagny!['address_mail']} - Tél:  ${compagny!['phone_fix']} / ${compagny!['phone_mobil']} 
        Siège Social:  ${compagny!['address_phy']} - RCCM : ${compagny!['nb_contribuable']} - N°CC : ${compagny!['nb_commerce']} 
''',
          style: pw.TextStyle(fontSize: 10),
        ),
      ),
    ]);
  }
}
