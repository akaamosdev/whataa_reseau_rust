import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ImprimerClientPDF extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> articles;
  const ImprimerClientPDF({super.key, required this.articles});

  @override
  State<ImprimerClientPDF> createState() => _ImprimerClientPDFState();
}

class _ImprimerClientPDFState extends State<ImprimerClientPDF> {
  Map<String, dynamic>? compagny;
  String logo = "";
  List<Map<String, dynamic>> article = [];
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    article = await widget.articles;
    setState(() {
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
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(
            20, 20, 20, 20), // Adjust margins as needed
        pageFormat: format,
        build: (pw.Context context) => [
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
                            pw.MemoryImage(File(logo).readAsBytesSync()))),
                    pw.SizedBox(
                        child: pw.Column(children: [
                      pw.Text(
                          'Fait le, ${dateFormatter.format(DateTime.parse(DateTime.now().toString()))}'),
                      /*  pw.Text("Bon de commande"), */
                      // pw.Text(" N°: 20240001"),
                    ]))
                  ]),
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
                                      fontWeight: pw.FontWeight.bold)),
                              pw.Text("${compagny!['address_mail']}",
                                  style: const pw.TextStyle(
                                    fontSize: 11,
                                  )),
                              pw.Text(
                                  "Tél: ${compagny!['phone_mobil']} / ${compagny!['phone_fix']}",
                                  style: const pw.TextStyle(
                                    fontSize: 11,
                                  )),
                              pw.Text("RCCM: ${compagny!['nb_commerce']}",
                                  style: const pw.TextStyle(
                                    fontSize: 11,
                                  )),
                              pw.Text("N°CC : ${compagny!['nb_contribuable']}",
                                  style: const pw.TextStyle(
                                    fontSize: 11,
                                  )),
                            ])),
                  ]),
              pw.SizedBox(height: 10),
              pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.black),
                  children: [
                    pw.TableRow(
                        decoration: const pw.BoxDecoration(
                            color: PdfColors.deepOrange100),
                        children: [
                          pw.Container(
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Code'))),
                          pw.Container(
                              width: 170,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Denomination'))),
                          pw.Container(
                              width: 40,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Mobile',
                                      textAlign: pw.TextAlign.center))),
                          pw.Container(
                              width: 40,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Tél',
                                      textAlign: pw.TextAlign.center))),
                          pw.Container(
                              width: 40,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Email',
                                      textAlign: pw.TextAlign.right))),
                          pw.Container(
                              width: 45,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('N°RC',
                                      textAlign: pw.TextAlign.right))),
                          pw.Container(
                              width: 45,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('N° CC',
                                      textAlign: pw.TextAlign.right))),
                          pw.Container(
                              width: 60,
                              child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(3),
                                  child: pw.Text('Solde',
                                      textAlign: pw.TextAlign.right))),
                        ]),
                    ...List.generate(
                      article.length,
                      (index) => pw.TableRow(
                          //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                          children: [
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["code"],
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.left,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["denomination"],
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.left,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["phone_mobil"].toString(),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.center,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["phone_fix"].toString(),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.center,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["address_mail"].toString(),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.right,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["nb_commerce"].toString(),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.right,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  article[index]["nb_contribuable"].toString(),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.right,
                                )),
                            pw.Padding(
                                padding: const pw.EdgeInsets.all(3),
                                child: pw.Text(
                                  oCcy.format(article[index]["solde"]),
                                  style: const pw.TextStyle(fontSize: 10),
                                  textAlign: pw.TextAlign.right,
                                )),
                          ]),
                    ),
                  ]),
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
    return pw.Column(children: [
      pw.Divider(),
      pw.Container(
        alignment: pw.Alignment.center,
        child: pw.Text(
          '''
        Email : ${compagny!['address_mail']} - Tél:  ${compagny!['phone_fix']} / ${compagny!['phone_mobil']} 
        Siège Social:  ${compagny!['address_phy']} - RCCM : ${compagny!['nb_contribuable']} - N°CC : ${compagny!['nb_commerce']} 
''',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ),
    ]);
  }
}
