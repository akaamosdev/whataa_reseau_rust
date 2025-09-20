import 'dart:io';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/document_controller.dart';
import 'dart:typed_data';

final oCcy = NumberFormat("#,###.##", "fr");
final oCcyT = NumberFormat("#,###.##", "fr");
DateFormat dateFormatter = DateFormat("dd/MM/yyyy HH:mm:ss");
///--------------------------------------------------------------
//---------------------------------------------------------------

Future<Uint8List> ticketFacture(
  docId,
) async {
  var id = await getCompagnyId();
  var compagny = await constantById("compagnies", id);
  var data= await getDataTicket(docId);
  var doc= data[0];
  var lignes= data[1];
    

  final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true,title: "tichet");

  pdf.addPage(
    pw.Page(
      margin: const pw.EdgeInsets.fromLTRB(
        8,
        0,
        13,
        10,
      ), // Adjust margins as needed
      pageFormat: PdfPageFormat.roll80,
      build:
          (pw.Context context) => pw.Padding(padding: pw.EdgeInsets.only(right: 10,bottom: 30),child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: <pw.Widget>[
              pw.SizedBox(
                height: 40,
                child: pw.Image(
                  pw.MemoryImage(File(compagny['logo']).readAsBytesSync()),
                  fit: pw.BoxFit.contain,
                ),
              ),
              pw.Text(
                compagny['denomination'].toString().toUpperCase(),
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'Tél : ${compagny['phone_mobil'].toString().toUpperCase()}',
                style: pw.TextStyle(),
              ),
              pw.Text(
                'Client : ${doc['denomination'].toString().toUpperCase()}',
                style: pw.TextStyle(),
              ),
              pw.Text(
                'Caissière : ${doc['name']}',
                style: pw.TextStyle(),
              ),
              pw.Text(
                'Ticket N° : ${doc['document_num'].toString().toUpperCase()}',
                style: pw.TextStyle(),
              ),
              pw.Divider(),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.white),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.deepOrange100,
                    ),
                    children: [
                      pw.Container(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.all(3),
                          child: pw.Text(
                            'Article',
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ),
                      ),
                      pw.Container(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.all(3),
                          child: pw.Text(
                            'Qté',
                            style: const pw.TextStyle(fontSize: 9),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      ),
                      pw.Container(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.all(3),
                          child: pw.Text(
                            'P.U',
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ),
                      ),
                      pw.Container(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.all(3),
                          child: pw.Text(
                            'Rse',
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ),
                      ),
                      pw.Container(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.all(3),
                          child: pw.Text(
                            'Total',
                            style: const pw.TextStyle(fontSize: 9),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ...List.generate(
                    lignes.length,
                    (index) => pw.TableRow(
                      //decoration: pw.BoxDecoration(color:PdfColors.deepOrange100 ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 3,
                          ),
                          child: pw.Text(
                            lignes[index]["name"].toString().length > 18
                                ? lignes[index]["name"].toString().substring(
                                  0,
                                  18,
                                )
                                : lignes[index]["name"].toString(),
                            style: const pw.TextStyle(fontSize: 8),
                            textAlign: pw.TextAlign.left,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 3,
                          ),
                          child: pw.Text(
                            oCcyT.format(lignes[index]['qte']),
                            style: const pw.TextStyle(fontSize: 8),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 3,
                          ),
                          child: pw.Text(
                            oCcyT.format(lignes[index]['prix_vente_ttc']),
                            style: const pw.TextStyle(fontSize: 8),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 3,
                          ),
                          child: pw.Text(
                            oCcyT.format(lignes[index]['montant_remise']),
                            style: const pw.TextStyle(fontSize: 8),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 3,
                          ),
                          child: pw.Text(
                            oCcyT.format(lignes[index]['montant_net']),
                            style: const pw.TextStyle(fontSize: 8),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Total avant remise : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                  pw.Text(
                    oCcyT.format(doc['montant_ttc']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                ],
              ),
              doc["montant_remise"] != 0
                  ? pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Remise : ',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                      ),
                      pw.Text(
                        oCcyT.format(doc['montant_remise']),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                      ),
                    ],
                  )
                  : pw.Text(''),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Net payer : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                  pw.Text(
                    oCcyT.format(doc['montant_net']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                ],
              ),
              /* customise.isNotEmpty &&
                      customise[0] == '1' &&
                      compagny['taux_tva'] != 0
                  ? pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Dont TVA ${compagny['taux_tva']}% : ',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                      ),
                      pw.Text(
                        oCcyT.format(
                          (doc.montant_net! * (compagny['taux_tva'] / 100)) /
                              (1 + (compagny['taux_tva'] / 100)),
                        ),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                      ),
                    ],
                  )
                  : pw.Text(""), */
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Espèce client : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                  pw.Text(
                    oCcyT.format(doc['montant_client']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Monnaie : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                  pw.Text(
                    oCcyT.format(doc["monnaie"]),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 9),
                  ),
                ],
              ),
              pw.Divider(thickness: 0.01),
              pw.Text(dateFormatter.format(DateTime.now())),
              pw.Text('Merci à la prochaine'),
            /* pw.Container(margin: pw.EdgeInsets.only(top: 100),height: 100,child: pw.Text("............................")),
            pw.Container(margin: pw.EdgeInsets.only(top: 100),child: pw.Text("............................")), */
            ],
          ),),
    ),
  );
  
  return pdf.save();
}
