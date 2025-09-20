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

class RecuFournisseurPage extends StatefulWidget {
  String reglementId;
  RecuFournisseurPage({super.key, required this.reglementId});

  @override
  State<RecuFournisseurPage> createState() => _RecuFournisseurPageState();
}

class _RecuFournisseurPageState extends State<RecuFournisseurPage> {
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

    var regle = await detailReglementFournisseur(widget.reglementId);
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
    final PdfPageFormat a5 = PdfPageFormat.a5.landscape;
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
        pageFormat: a5,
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
                      width: 80,
                      child: pw.Row(
                        children: [
                          pw.Image(
                        pw.MemoryImage(File(logo).readAsBytesSync()),
                        fit: pw.BoxFit.contain,
                        height: 50,
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('${compagny!['denomination']}'.toUpperCase(),style: pw.TextStyle(fontSize: 14,fontWeight: pw.FontWeight.bold)),
                      pw.Text('${compagny!['phone_mobil']} / ${compagny!['phone_fix']}'),
                      pw.Text('${compagny!['address_mail']}'),
                        ]
                      )
                        ]
                      )
                    ),
                    pw.Container(
                      width: 160,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Fournisseur'.toUpperCase(),
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                            
                            ),
                          ),
                          pw.Text('${reglement!['denomination']}'),
                          pw.Text('${reglement!['phone_mobil']}'),
                          pw.Text('${reglement!['address_mail']}'),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.red100,
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Text(
                        'RECU N°:',
                        style: pw.TextStyle(fontSize: 16),
                      ),
                    ),
                    pw.SizedBox(width: 3),
                    pw.Text(
                      "${reglement!['reglement_num']}",
                      style: pw.TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      children: [
                        pw.Text(
                          "Nous avons bien reçu votre paiement de la sommes de : ",
                        ),
                        pw.Text(
                          ' ${oCcy.format(reglement!['montant'])} $devise ',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),

                    pw.Text(
                      '(${SpellingNumber(lang: "fr").convert(reglement!['montant'].round()).toCapitalize()} $devise)',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Row(
                      children: [
                        pw.Text("A la date du "),
                        pw.Text(
                          dateFormatter.format(
                            DateTime.parse(reglement!['reglement_date']),
                          ),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                    pw.Row(
                      children: [
                        pw.Text("Votre solde actuel est de  "),
                        pw.Text(
                          '${oCcy.format(reglement!['solde'])} $devise',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 20),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("Visa du fournisseur",style: pw.TextStyle(fontWeight: pw.FontWeight.bold, decoration:pw.TextDecoration.underline)),
                        pw.Text("Visa du gerant",style: pw.TextStyle(fontWeight: pw.FontWeight.bold,decoration: pw.TextDecoration.underline)),
                        
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 150),
                _buildFooter(context),
              ],

            ),

         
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
