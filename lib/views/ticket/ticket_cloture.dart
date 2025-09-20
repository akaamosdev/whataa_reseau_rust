import 'dart:io';

import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';

final oCcy = NumberFormat("##0", "fr");
final oCcyT = NumberFormat("#,###.##", "fr");
DateFormat dateFormatter = DateFormat("dd/MM/yyyy HH:mm:ss");

class CloturePage extends StatefulWidget {
  final String userName;
  final Map<String, dynamic> compagny;
  const CloturePage(
      {super.key, required this.compagny, required this.userName});

  @override
  State<CloturePage> createState() => _CloturePageState();
}

class _CloturePageState extends State<CloturePage> {
  Map<String, dynamic> totaux = {};
  double sale = 0, nb_ticket = 0, qty_sale = 0, t_remise = 0;
  void saleDay() async {
    var allMarge = await saleUserToday();
    setState(() {
      sale = allMarge.fold(
          0.0, (previousValue, element) => previousValue + element['sale']);
      nb_ticket = allMarge.fold(0.0,
          (previousValue, element) => previousValue + element['nb_ticket']);
      qty_sale = allMarge.fold(
          0.0, (previousValue, element) => previousValue + element['qty_sale']);
      t_remise = allMarge.fold(
          0.0, (previousValue, element) => previousValue + element['t_remise']);
      totaux = {
        'sale': sale,
        'nb_ticket': nb_ticket,
        'qty_sale': qty_sale,
        't_remise': t_remise
      };
    });
  }

  @override
  void initState() {
    super.initState();
    saleDay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 3,
          height: MediaQuery.of(context).size.height - 80,
          child: PdfPreview(
            build: (format) =>
                ticketCloture(widget.compagny, widget.userName, totaux),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          
        },
        child: const Icon(Icons.chevron_left),
      ),
    );
  }
}

Future<Uint8List> ticketCloture(
    compagny, String userName, Map<String, dynamic> totaux) async {
  final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);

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
              height: 50,
              child: pw.Image(
                  pw.MemoryImage(File(compagny['logo']).readAsBytesSync()))),
          pw.Text(compagny['denomination'].toString().toUpperCase(),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Tél : ${compagny['phone_mobil'].toString().toUpperCase()}',
              style: pw.TextStyle()),
          pw.Text('Caissier.ère : ${userName.toString().toUpperCase()}',
              style: pw.TextStyle()),
          pw.Divider(),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Vente total : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(oCcyT.format(totaux['sale']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Nombre de ticket : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(oCcyT.format(totaux['nb_ticket']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Quantité vendu : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(oCcyT.format(totaux['qty_sale']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Remise total : ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(oCcyT.format(totaux['t_remise']),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 0.01),
          pw.Text(dateFormatter.format(DateTime.now())),
          pw.Text('Merci à la prochaine')
        ],
      ),
    ),
  );
  return pdf.save();
}
