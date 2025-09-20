import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:printing/printing.dart';

class ModelFactureVente extends StatefulWidget {
  const ModelFactureVente({super.key});

  @override
  State<ModelFactureVente> createState() => _ModelFactureVenteState();
}

class _ModelFactureVenteState extends State<ModelFactureVente> {
  Future<Uint8List> generatePdf() async {
    // Create PDF document
    final PdfDocument document = PdfDocument();
    // Add Page
    final PdfPage page = document.pages.add();
    final Size pageSize = page.getClientSize();
    final PdfGraphics graphics = page.graphics;

    // Load Image from assets
    final ByteData imageData = await rootBundle.load('assets/images/logo.png');
    final Uint8List imageBytes = imageData.buffer.asUint8List();

    // Draw Image in PDF
    final PdfBitmap image = PdfBitmap(imageBytes);
    graphics.drawImage(image, Rect.fromLTWH(0, 0, 100, 50));
    // Create Table
    final PdfGrid grid = PdfGrid();
    grid.columns.add(count: 3);

    // Add Header Row
    final PdfGridRow headerRow = grid.headers.add(1)[0];
    headerRow.cells[0].value = 'Customer ID';
    headerRow.cells[1].value = 'Contact Name';
    headerRow.cells[2].value = 'Country';
    headerRow.style.font = PdfStandardFont(PdfFontFamily.helvetica, 12, style: PdfFontStyle.bold);

    // Add Data Rows
    PdfGridRow row = grid.rows.add();
    row.cells[0].value = 'ALFKI';
    row.cells[1].value = 'Maria Anders';
    row.cells[2].value = 'Germany';

    row = grid.rows.add();
    row.cells[0].value = 'ANATR';
    row.cells[1].value = 'Ana Trujillo';
    row.cells[2].value = 'Mexico';

    row = grid.rows.add();
    row.cells[0].value = 'ANTON';
    row.cells[1].value = 'Antonio Moreno';
    row.cells[2].value = 'Mexico';

    // Draw Table
    grid.draw(
      page: page,
      bounds: Rect.fromLTWH(0, 60, page.getClientSize().width, page.getClientSize().height),
    );

    // Save PDF Document
    List<int> bytes = await document.save();
    document.dispose();

    return Uint8List.fromList(bytes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Preview')),
       backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 1.5,
          child: PdfPreview(
            canChangePageFormat: false,
            build: (format) => generatePdf(),
            allowSharing: true,
            canDebug: true,
            allowPrinting: true,
          ),
        ),
      ),
    );
  }
}
