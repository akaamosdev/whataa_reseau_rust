import 'dart:io';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:whataa/controllers/constant_controller.dart';

pw.Widget buildFooter(Map<String, dynamic> compagny) {
  return pw.Column(
    children: [
      pw.Divider(),
      pw.Container(
        alignment: pw.Alignment.center,
        child: pw.Text('''
        Email : ${compagny['address_mail']} - Tél:  ${compagny['phone_fix']} / ${compagny['phone_mobil']} 
        Siège Social:  ${compagny['address_phy']} - RCCM : ${compagny['nb_contribuable']} - N°CC : ${compagny['nb_commerce']} 
''', style: const pw.TextStyle(fontSize: 10)),
      ),
    ],
  );
}

pw.Container headerTable(String titre, {bool posi = false}) {
  return pw.Container(
    child: pw.Padding(
      padding: const pw.EdgeInsets.all(3),
      child: pw.Text(
        titre,
        textAlign: posi ? pw.TextAlign.end : pw.TextAlign.left,
        style: pw.TextStyle(fontSize: 10),
      ),
    ),
  );
}

String dateFrenchFormat(String date) {
  return DateFormat('dd/MM/yyyy').format(DateTime.parse(date));
}

pw.Widget titleDocument(String title,String startDate, String endDate) {
  return pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: 10),
    child: pw.Text(
      "$title ${DateFormat('dd/MM/yyyy').format(DateTime.parse(startDate))} Au ${DateFormat('dd/MM/yyyy').format(DateTime.parse(endDate))}",
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)
    ),
  );
}

//header document
Future<pw.Widget> heardeDoc() async {
  var id = await getCompagnyId();
  var compagny = await constantById("compagnies", id);
  String logo = compagny['logo'];
  String devise = compagny['capital_so'];
  return pw.Column(
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.SizedBox(
            height: 50,
            child: pw.Container(
              child: pw.Image(
                pw.MemoryImage(File(logo).readAsBytesSync()),
                fit: pw.BoxFit.cover,
                width: 100,
              ),
              decoration: const pw.BoxDecoration(),
              alignment: pw.Alignment.centerLeft,
            ),
          ),
          pw.SizedBox(
            child: pw.Column(
              children: [
                pw.Text(
                  'Fait le, ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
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
                  "${compagny['denomination']} ".toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.blue,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  "${compagny['address_mail']}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  "Tél: ${compagny['phone_mobil']} / ${compagny['phone_fix']}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  "RCCM: ${compagny['nb_commerce']}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  "N°CC : ${compagny['nb_contribuable']}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
      /* pw.SizedBox(height: 10), */
    ],
  );
}
