import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/controllers/document_controller.dart';
import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/views/ticket/facture.dart';
import 'package:whataa/views/ventes/create.dart';
import 'package:whataa/views/ventes/exports/document.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FAClientIndexPage extends StatefulWidget {
  const FAClientIndexPage({super.key});

  @override
  State<FAClientIndexPage> createState() => _FAClientIndexPageState();
}

class _FAClientIndexPageState extends State<FAClientIndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  late Future<List<Map<String, dynamic>>> documents;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  String logo="";
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      documents = ventePaginate(offset: ofset, type_doc: 2);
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
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed("/ventes");
                            },
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const Text(
                            'Factures client',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      onChanged: (value) async {
                        setState(() {
                          documents = documentClientSearch(value, type: 2);
                        });
                      },
                      style: const TextStyle(height: 0.8),
                      decoration: InputDecoration(
                        labelText: "Chercher ici",
                        suffixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height / 1.12,
                child: SingleChildScrollView(
                  child: FutureBuilder(
                    future: documents,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return Text("Error : ${snapshot.error}");
                      } else {
                        dataLenght = snapshot.data!.length;
                        return SizedBox(
                          width: double.infinity,
                          child: DataTable(
                            columnSpacing: 35,
                            columns: const [
                              DataColumn(label: Text('N° Facture')),
                              DataColumn(label: Text('Date ')),
                              DataColumn(label: Text('Client')),
                              DataColumn(label: Text('TVA')),
                              DataColumn(label: Text('M.TTC')),
                              DataColumn(label: Text('Remise')),
                              DataColumn(label: Text('M.Net')),
                              DataColumn(label: Text('Payé')),
                              DataColumn(label: Text('Reste')),
                              DataColumn(label: Text('Statut')),
                              DataColumn(label: Text('Action')),
                            ],
                            rows:
                                snapshot.data!.map((document) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Text('${document['document_num']}'),
                                      ),
                                      DataCell(
                                        Text(
                                          '${formatDate(document['document_date'])}',
                                        ),
                                      ),
                                      DataCell(Text('${document['denomination']}')),
                                      DataCell(
                                        Text(
                                          oCcy.format(
                                            document['montant_tva'] ?? 0,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          oCcy.format(
                                            document['montant_ttc'] ?? 0,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          oCcy.format(
                                            document['montant_remise'] ?? 0,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          oCcy.format(
                                            document['montant_net'] ?? 0,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(oCcy.format(document['paye'] ?? 0)),
                                      ),
                                      DataCell(
                                        Text(oCcy.format(document['reste'] ?? 0)),
                                      ),
                                      DataCell(
                                        document['reste'] == 0
                                            ? const Text(
                                              "Soldé",
                                              style: TextStyle(
                                                color: Colors.green,
                                              ),
                                            )
                                            : const Text(
                                              "Non Soldé",
                                              style: TextStyle(color: Colors.red),
                                            ),
                                      ),
                                      DataCell(
                                        Row(
                                          children: [
                                            PopupMenuButton<String>(
                                              elevation: 0,
                                              onSelected: (value) async {
                                                // Action lorsqu'on clique sur un élément
                                                if (value == 'a4') {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) =>
                                                          //ModelFactureVente()
                                                          PdfDocumentVentePage(
                                                            documentId:
                                                                document['id'],
                                                          ),
                                                    ),
                                                  );
                                                } else if (value == 'ticket') {
                                                  if (document['montant_client']!=null) {
                                                    await Printing.layoutPdf(
                                                    onLayout:
                                                        (
                                                          PdfPageFormat format,
                                                        ) async =>
                                                            await ticketFacture(
                                                              document['id']),
                                                  );
                                                  }else{
                                                    msgScalfold(context, "Facture non réglé");
                                                  }
                                                  
                                                }
                                              },
                                              itemBuilder:
                                                  (BuildContext context) => [
                                                    const PopupMenuItem<String>(
                                                      value: 'a4',
                                                      child: Text(
                                                        'Impression A4',
                                                      ),
                                                    ),
                                                    const PopupMenuItem<String>(
                                                      value: 'ticket',
                                                      child: Text('Ticket'),
                                                    ),
                                                  ],
                                            ),
                          
                                            ///////
                                            document['reste'] != 0
                                                ? Row(
                                                  children: [
                                                    IconButton(
                                                      tooltip: "Editer ${document['id']}",
                                                      icon: const Icon(
                                                        Icons.edit,
                                                        color: Colors.black,
                                                      ),
                                                      onPressed: () {
                                                        Navigator.of(
                                                          context,
                                                        ).push(
                                                          MaterialPageRoute(
                                                            builder:
                                                                (
                                                                  _,
                                                                ) => CreateVenteDocumentPage(
                                                                  typeDoc: 2,
                                                                  documentId:
                                                                      document['id'],
                                                                  typeDocument:
                                                                      "Facture client",
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    IconButton(
                                                      tooltip:
                                                          "Supprimer document",
                                                      icon: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                      ),
                                                      onPressed: () {
                                                        confirmeDelete(
                                                          context,
                                                          document['id'],
                                                          loadData,
                                                        );
                                                      },
                                                    ),
                                                  ],
                                                )
                                                : const SizedBox(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        pageNumber > 1
                            ? Colors.deepOrange.shade200
                            : Colors.white,
                      ),
                    ),
                    onPressed: () {
                      if (pageNumber > 1) {
                        pageNumber--;
                        loadData();
                      }
                    },
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Prècédent'),
                  ),
                  ElevatedButton.icon(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        dataLenght == pageSize
                            ? Colors.deepOrange.shade200
                            : Colors.white,
                      ),
                    ),
                    onPressed: () async {
                      if (dataLenght == pageSize) {
                        pageNumber++;
                        loadData();
                      }
                    },
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Suivant'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => CreateVenteDocumentPage(
                    documentId: "",
                    typeDoc: 2,
                    typeDocument: "Facture client ",
                  ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  //
  Future<void> approuveDoc(String id) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Alert"),
          content: const Text("Vous êtes sûr de vouloir confirmer la facture"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              child: const Text('Non'),
            ),
            TextButton(
              onPressed: () async {
                await documentConfirme(id);
                loadData();

                Navigator.pop(context, 'Oui');
              },
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );
  }
}
