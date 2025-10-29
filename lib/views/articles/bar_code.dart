import 'dart:typed_data';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GenerateBarCode extends StatefulWidget {
  final List articleData;
  const GenerateBarCode({super.key, required this.articleData});

  @override
  State<GenerateBarCode> createState() => _GenerateBarCodeState();
}

class _GenerateBarCodeState extends State<GenerateBarCode> {
  final oCcy = NumberFormat("#,###.##", "fr");
  String compagnyName = '';

  ///

  DateFormat dateFormatter = DateFormat("dd/MM/yyyy");
  getData() async {
    var id = await getCompagnyId();
    var compa = await constantById("compagnies", id);
    setState(() {
      compagnyName = compa['denomination']??"";
    });
  }

  @override
  void initState() {
    getData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width / 2,
              height: MediaQuery.of(context).size.width / 2.8,
              child: PdfPreview(
                build: (format) => _generatePdf(format),
              ),
            ),
          ],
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

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_5, compress: true);
    pdf.addPage(
      pw.Page(
          // Adjust margins as needed
          pageFormat: PdfPageFormat.roll80,
          margin: const pw.EdgeInsets.fromLTRB(3, 3, 3, 3),
          build: (pw.Context context) => pw.Center(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Container(
                        child: pw.Text(compagnyName,
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Container(
                        child: pw.Text('${widget.articleData[1]}',
                            textAlign: pw.TextAlign.center)),
                    pw.BarcodeWidget(
                        barcode: Barcode.code39(),
                        data: "${widget.articleData[0]}",
                        height: 80,
                        width: 200),
                    pw.Container(
                        child:
                            pw.Text('${oCcy.format(widget.articleData[2])}F')),
                  ],
                ),
              )),
    );
    return pdf.save();
  }
}
