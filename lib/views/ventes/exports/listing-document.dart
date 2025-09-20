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
import 'package:spelling_number/spelling_number.dart';

class GenerateEditionClient extends StatefulWidget {
  int typeDoc;
  String dateDebut, dateEnd, clientId;
  GenerateEditionClient(
      {super.key,
      required this.typeDoc,
      required this.dateDebut,
      required this.dateEnd,
      required this.clientId});

  @override
  State<GenerateEditionClient> createState() => _GenerateEditionClientState();
}

class _GenerateEditionClientState extends State<GenerateEditionClient> {
  List<DetailDocument> documents = [];
  String typeDocument = "";
  List<LigneDocCu>? lignes;
  Map<String, dynamic>? compagny;
  String logo = "";
  final oCcy = NumberFormat("#,###.##", "fr");

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  DateTime selectedDate = DateTime.now();
  loadData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    int? type;
    switch (widget.typeDoc) {
      case 0:
        type = 21;
        typeDocument = "Bon de commande";
        break;
      case 1:
        type = 22;
        typeDocument = "Bon de livraison";
        break;
      case 2:
        type = 23;
        typeDocument = "Facture de retour";
        break;
      case 3:
        type = 2;
        typeDocument = "Facture";
        break;
      case 4:
        type = 15;
        break;
      default:
    }

    List<DetailDocument> docs = await documentClientByTypeEdition(
        typeDoc: type!,
        startDate: widget.dateDebut,
        endDate: widget.dateEnd,
        clientId: widget.clientId);
    setState(() {
      documents.addAll(docs);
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
    final font = await PdfGoogleFonts.nunitoExtraLight();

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
                        child: pw.Container(
                            child: pw.Image(pw.MemoryImage(File(logo).readAsBytesSync()),
                                fit: pw.BoxFit.cover, width: 50),
                            decoration: const pw.BoxDecoration(),
                            alignment: pw.Alignment.centerLeft)),
                    pw.SizedBox(
                        child: pw.Column(children: [
                      pw.Text('Fait le, ${dateFormatter.format(selectedDate)}'),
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
              for (DetailDocument document in documents)
                getDocumentContent(document),
            ],
          ),
        ],
        footer: _buildFooter,
      ),
    );
    return pdf.save();
  }

  //
  pw.Widget getDocumentContent(DetailDocument document) {
    return pw.SizedBox(
        child: pw.Column(
      children: [
        pw.Row(children: [
          pw.Text("$typeDocument N°: ".toUpperCase(),
              style: const pw.TextStyle(fontSize: 12)),
          pw.Text(document.document_num,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.red)),
        ]),
        pw.Row(children: [
          pw.Text("Date : ".toUpperCase(),
              style: const pw.TextStyle(fontSize: 12)),
          pw.Text(
              dateFormatter.format(DateTime.parse(document.document_date.toString())),
              style: const pw.TextStyle(fontSize: 12)),
        ]),
        pw.Row(children: [
          pw.Text("Client : ".toUpperCase(),
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.blue)),
          pw.Text(document.fournisseur,
              style: const pw.TextStyle(fontSize: 12)),
        ]),
        pw.SizedBox(height: 10),
        pw.Table(border: pw.TableBorder.all(color: PdfColors.black), children: [
          pw.TableRow(
              decoration:
                  const pw.BoxDecoration(color: PdfColors.deepOrange100),
              children: [
                pw.Container(
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text('Ref'))),
                pw.Container(
                    width: 200,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text('Désignation'))),
                pw.Container(
                    width: 40,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child:
                            pw.Text('Unité', textAlign: pw.TextAlign.center))),
                pw.Container(
                    width: 40,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text('Qté', textAlign: pw.TextAlign.center))),
                pw.Container(
                    width: 40,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text('P.U', textAlign: pw.TextAlign.right))),
                pw.Container(
                    width: 45,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child:
                            pw.Text('Remise', textAlign: pw.TextAlign.right))),
                pw.Container(
                    width: 70,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text('Montant HT',
                            textAlign: pw.TextAlign.right))),
              ]),
          ...List.generate(
            document.lignes.length,
            (index) {
              return pw.TableRow(
                  //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                  children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].codeBar!,
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.left,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].article!,
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.left,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].unite ?? "",
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.center,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          oCcy.format(document.lignes[index].qty!),
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.center,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].priceSeller != null ? oCcy.format(document.lignes[index].priceSeller!) : "",
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].montantRemise != null ? oCcy.format(document.lignes[index].montantRemise!) : "",
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right,
                        )),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(
                          document.lignes[index].total != null ? oCcy.format(document.lignes[index].total!) : "",
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right,
                        )),
                  ]);
            },
          ),
        ]),
        pw.Align(
          alignment: pw.Alignment.bottomRight,
          child: pw.Container(
            width: 173,
            child: pw.Table(border: pw.TableBorder.all(), children: [
              pw.TableRow(children: [
                pw.Container(
                  width: 95,
                  child: pw.Padding(
                      padding: const pw.EdgeInsets.all(3),
                      child: pw.Text('Montatnt HT',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 10))),
                ),
                pw.Container(
                    width: 80,
                    child: pw.Padding(
                        padding: const pw.EdgeInsets.all(3),
                        child: pw.Text(oCcy.format(document.mont_ht),
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 10)))),
              ]),
              document.montant_remise != 0
                  ? pw.TableRow(children: [
                      pw.Container(
                        width: 95,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text('Remise',
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10))),
                      ),
                      pw.Container(
                        width: 80,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text(
                                oCcy.format(document.montant_remise),
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10))),
                      )
                    ])
                  : const pw.TableRow(children: []),
              document.montant_airsi != 0
                  ? pw.TableRow(children: [
                      pw.Container(
                        width: 95,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text('AIRSI',
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10))),
                      ),
                      pw.Container(
                        width: 80,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text(
                                oCcy.format(document.montant_airsi),
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold))),
                      ),
                    ])
                  : const pw.TableRow(children: []),
              document.montant_tva != 0
                  ? pw.TableRow(children: [
                      pw.Container(
                        width: 95,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text('TVA',
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10))),
                      ),
                      pw.Container(
                        width: 80,
                        child: pw.Padding(
                            padding: const pw.EdgeInsets.all(3),
                            child: pw.Text(
                                oCcy.format(document.montant_tva),
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10))),
                      ),
                    ])
                  : const pw.TableRow(children: []),
              pw.TableRow(children: [
                pw.Container(
                  width: 95,
                  child: pw.Padding(
                      padding: const pw.EdgeInsets.all(3),
                      child: pw.Text('Montant Net',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 10))),
                ),
                pw.Container(
                  width: 80,
                  child: pw.Padding(
                      padding: const pw.EdgeInsets.all(3),
                      child: pw.Text(oCcy.format(document.montant_net),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 10))),
                ),
              ]),
            ]),
          ),
        ),
      ],
    ));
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
