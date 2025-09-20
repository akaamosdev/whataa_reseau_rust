import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Widget headerPage(String logo, Map<String, dynamic> compagny) {
  return pw.Column(
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.SizedBox(
            height: 50,
            child: pw.Image(pw.MemoryImage(File(logo).readAsBytesSync())),
          ),
          pw.SizedBox(
            child: pw.Column(
              children: [
                pw.Text(
                  'Fait le, ${DateFormat('dd/MM/yyyy').format(DateTime.parse(DateTime.now().toString()))}',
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
                    decoration: pw.TextDecoration.underline,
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
    ],
  );
}
