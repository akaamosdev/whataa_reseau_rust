import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

final oCcy = NumberFormat("#,###.##", "fr");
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

pw.Text textGras(String textC) {
  return pw.Text(
    textC.toUpperCase(),
    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
  );
}

pw.Align totauxFooter(Map<String, dynamic> document, String devise) {
  return pw.Align(
    alignment: pw.Alignment.bottomRight,
    child: pw.Container(
      padding: pw.EdgeInsets.all(3),
      width: 176,
      decoration: pw.BoxDecoration(),
      child: pw.Column(
        children: [
          document['montant_tva'] != 0
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGras("Montant HT : "),
                      textGras('${oCcy.format(document['mont_ht'])} $devise'),
                    ],
                  ),
                  pw.Divider(color: PdfColors.black, indent: 0.5),
                ],
              )
              : pw.Text(''),
          document['montant_tva'] != 0
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGras("Montant TVA : "),
                      textGras(
                        '${oCcy.format(document['montant_tva'])} $devise',
                      ),
                    ],
                  ),
                  pw.Divider(color: PdfColors.black, indent: 0.5),
                ],
              )
              : pw.Text(''),

          document['montant_airsi'] != 0
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGras("AIRSI : "),
                      textGras(
                        '${oCcy.format(document['montant_airsi'])} $devise',
                      ),
                    ],
                  ),
                  pw.Divider(color: PdfColors.black, indent: 0.5),
                ],
              )
              : pw.Text(''),

          document['montant_remise'] != 0
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGras("Remise : "),
                      textGras(
                        '${oCcy.format(document['montant_remise'])} $devise',
                      ),
                    ],
                  ),
                  pw.Divider(color: PdfColors.black, indent: 0.5),
                ],
              )
              : pw.Text(''),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              textGras("Net A Payer : "),
              textGras('${oCcy.format(document['mont_ht'])} $devise'),
            ],
          ),
          pw.Divider(color: PdfColors.black, indent: 0.5),
          document['reste'] != 0 &&
                  (document['type_doc'] == 1 || document['type_doc'] == 2)
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGrasRed("Payer : "),
                      textGrasRed(
                        '${oCcy.format(document['montant_net'] - document['reste'])} $devise',
                      ),
                    ],
                  ),
                ],
              )
              : pw.Text(''),
          pw.SizedBox(height: 5),
          document['reste'] != 0 &&
                  (document['type_doc'] == 1 || document['type_doc'] == 2)
              ? pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      textGrasRed("Reste à payer : "),
                      textGrasRed('${oCcy.format(document['reste'])} $devise'),
                    ],
                  ),
                ],
              )
              : pw.Text(''),
        ],
      ),
    ),
  );
}
