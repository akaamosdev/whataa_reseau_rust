import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/fournisseur_controller.dart';
import 'package:whataa/views/fournisseurs/create.dart';
import 'package:whataa/views/fournisseurs/detail.dart';
import 'package:whataa/views/fournisseurs/imprimer.dart';
import 'package:whataa/views/fournisseurs/mvt-compte.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FournisseurPage extends StatefulWidget {
  const FournisseurPage({super.key});

  @override
  State<FournisseurPage> createState() => _FournisseurPageState();
}

class _FournisseurPageState extends State<FournisseurPage> {
  late Future<List<Map<String, dynamic>>> fournisseurs;
  final oCcy = NumberFormat("#,###.##", "fr");
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  void loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      fournisseurs = fournisseurPaginate(ofset);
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
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            children: [
              IconButton(
                tooltip: "Retour",
                onPressed: () {
                  Navigator.of(context).pushNamed("/dashboard");
                },
                icon: const Icon(Icons.arrow_back),
              ),
            ],
          ),
        ),
        title: Row(
          children: [
            const Text(
              'Liste des fournisseurs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) =>
                            ImprimerFournisseurPDF(fournisseurs: fournisseurs),
                  ),
                );
              },
              icon: const Icon(Icons.print),
              label: const Text('Imprimer'),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () {
                generateExcel(fournisseurs);
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Exporter'),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: "Retrait ou Versement Fournisseur",
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => MvtFournisseurPage()),
                  );
                },
                icon: const Icon(
                  Icons.money,
                  semanticLabel: "Retrait ou Versement client",
                ),
                label: const Text('Retrait/versement'),
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: 250,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextFormField(
                onChanged: (value) async {
                  setState(() {
                    fournisseurs = fournisseurSearch(value);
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
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.2,
              width: double.infinity,
              child: SingleChildScrollView(
                child: FutureBuilder(
                  future: fournisseurs,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("error : ${snapshot.error}");
                    } else {
                      dataLenght = snapshot.data!.length;
                      return DataTable(
                        columnSpacing: 30,
                        columns: const [
                          DataColumn(label: Text('Code')),
                          DataColumn(label: Text('Denomination ')),
                          DataColumn(label: Text('Mobile')),
                          DataColumn(label: Text('Téléphone')),
                          DataColumn(label: Text('Email')),
                          DataColumn(label: Text('N° RC')),
                          DataColumn(label: Text('N° CC')),
                          DataColumn(label: Text('Solde')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows:
                            snapshot.data!.map((fournisseur) {
                              return DataRow(
                                cells: [
                                  DataCell(Text('${fournisseur['code']}')),
                                  DataCell(
                                    Text('${fournisseur['denomination']}'),
                                  ),
                                  DataCell(
                                    Text('${fournisseur['phone_mobil']}'),
                                  ),
                                  DataCell(Text('${fournisseur['phone_fix']}')),
                                  DataCell(
                                    Text('${fournisseur['address_mail']}'),
                                  ),
                                  DataCell(
                                    Text("${fournisseur['nb_commerce']}"),
                                  ),
                                  DataCell(
                                    Text("${fournisseur['nb_contribuable']}"),
                                  ),
                                  DataCell(
                                    Text(oCcy.format(fournisseur['solde'])),
                                  ),
                                  DataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (builder) =>
                                                        DetailFournisseurPage(
                                                          fournisseurId:
                                                              fournisseur['id'],
                                                        ),
                                              ),
                                            );
                                          },
                                          icon: Icon(Icons.visibility),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.black,
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (_) =>
                                                        FournisseurCreatePage(
                                                          fournisseurId:
                                                              fournisseur['id'],
                                                        ),
                                              ),
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            if (fournisseur['nb_document'] ==
                                                null) {
                                              confirmeTable(
                                                context,
                                                "fournisseurs",
                                                fournisseur['id'],
                                                loadData,
                                              );
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    "Désolé veuillez supprimer tous les documends ce fournisseur d'abord.",
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => FournisseurCreatePage(fournisseurId: ""),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> confirmeDelete(String id) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Alert"),
          content: Text("Voulez vous supprimer cet élément"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Ok');
              },
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  void generateExcel(var art) async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await art;

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Code"),
      TextCellValue("Denomination"),
      TextCellValue("Mobile"),
      TextCellValue("Tél"),
      TextCellValue("Email"),
      TextCellValue("N°RC"),
      TextCellValue("N° CC"),
      TextCellValue("Adresse"),
      TextCellValue("boite postale"),
      TextCellValue("faxe"),
      TextCellValue("Solde"),
    ]);
    List.generate(
      arts.length,
      (index) => sheetObject.appendRow([
        TextCellValue(arts[index]['code']),
        TextCellValue(arts[index]['denomination'].toString()),
        TextCellValue(arts[index]['phone_mobil'].toString()),
        TextCellValue(arts[index]['phone_fix'].toString()),
        TextCellValue(arts[index]['address_mail'].toString()),
        TextCellValue(arts[index]['nb_commerce'].toString()),
        TextCellValue(arts[index]['nb_contribuable'].toString()),
        TextCellValue(arts[index]['address_phy'].toString()),
        TextCellValue(arts[index]['boite_postale'].toString()),
        TextCellValue(arts[index]['faxe'].toString()),
        TextCellValue(arts[index]['solde'].toString()),
      ]),
    );

    // Save the Excel file
    writeFileExcel(
      excel,
      "liste-fournisseur-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx",
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document enregistré avec succès')),
    );
  }

}
