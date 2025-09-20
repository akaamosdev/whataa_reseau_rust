import 'dart:io';
import 'dart:typed_data';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/document.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BonGeneratePage extends StatefulWidget {
 const BonGeneratePage({super.key});

  @override
  State<BonGeneratePage> createState() => _BonGeneratePageState();
}

class _BonGeneratePageState extends State<BonGeneratePage> {
  List<Map<String, dynamic>> articles=[];
  Map<String, dynamic>? compagny;
  final oCcy = NumberFormat("#,###.##", "fr");
  String logo="";

  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    var arts = await articleRuptures();

    setState(() {
      articles = arts;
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
        child: const Icon(Icons.chevron_left),
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);

    pw.Widget title(String titre,{double width=20}) {
      return pw.Container(
        width: width,
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(3),
          child: pw.Text("${titre}",style: pw.TextStyle(fontSize: 10)),
        ),
      );
    }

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
                              'Fait le, ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                            ),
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
                  pw.SizedBox(height: 10),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.black),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.deepOrange100,
                        ),
                        children: [
                          title("Code",width: 30),
                          title("Désignation",width:70),
                          title("Stock",width:20),
                          title("Qté Achat",width:30),
                          title("P.U",width:30),
                          title("Total",width:30),
                        ],
                      ),
                      ...List.generate(
                        articles.length,
                        (index){
                         var article= articles[index];
                          return pw.TableRow(
                          //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                          children: [
                            title(article['code_bar']),
                            title(article['name']),
                            title(article['stock'].toString()),
                            title(""),
                            title(""),
                            title(""),
                          ],
                        );
                        }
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
