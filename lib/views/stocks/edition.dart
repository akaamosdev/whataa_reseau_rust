import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/client_controller.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/article_controller.dart';
import '../../controllers/articles/famille.dart';
import '../../controllers/constant_controller.dart';
import 'index.dart';

class EditionStockPage extends StatefulWidget {
  const EditionStockPage({super.key});

  @override
  State<EditionStockPage> createState() => _EditionStockPageState();
}

class _EditionStockPageState extends State<EditionStockPage> {
  List<Map<String, dynamic>> articles = [
    {'artId': '', 'artName': 'Choisir'}
  ];
  String depotId = "";
  TextEditingController dateDebut = TextEditingController();
  TextEditingController dateEnd = TextEditingController();
  List<String> listEta = [
    "Etat du stock actuel",
    "Mouvement d'un article",
  ];
  List<Map<String, dynamic>> depots = [
    {'id': '', 'name': 'Tous les dépôts'}
  ];
  int _selectedValue = 0;
  String date_english_start = "";
  String articleId = "";
  void loadData() async {
    var arti = await articleAllSelects();
    var deps = await depotAllByDefaut();
    setState(() {
      articles.addAll(arti);
      depots.addAll(deps);
      if (deps.length == 1) {
        depotId = deps.first['id'];
      }
    });
  }

  @override
  void initState() {
    loadData();
    super.initState();
  }

  DateTime selectedDate = DateTime.now();
  Future<void> _selectDateStart() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      //locale: const Locale('fr', 'FR'), // Set the locale to French
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        date_english_start =
            '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-' '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
        dateDebut.text =
            '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage("assets/images/bg-naturel-03.jpg"),
              fit: BoxFit.cover,
              opacity: 1),
        ),
        child: Center(
          child: Container(
            height: MediaQuery.of(context).size.width / 3,
            width: MediaQuery.of(context).size.width / 3,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(15)),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      child: DropdownButtonFormField(
                        // decoration: inputDecoDrop("Dépôt de stock"),
                        items: depots
                            .map((depo) => DropdownMenuItem<String>(
                                  value: depo['id'],
                                  child: Text(depo['name']),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            depotId = value!;
                          });
                        },
                        value: depotId,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: [
                          Expanded(
                              child: TextFormField(
                            controller: dateDebut,
                            decoration: InputDecoration(
                              labelText: "Date début",
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () {
                                  _selectDateStart();
                                },
                              ),
                            ),
                            readOnly: true,
                          )),
                          const SizedBox(
                            width: 15,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: DropdownButtonFormField<String>(
                        items: articles.map((art) {
                          return DropdownMenuItem<String>(
                            value: art['artId'],
                            child: Text(art['artName']),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            articleId = value!;
                          });
                        },
                        value: articleId,
                      ),
                    ),
                    ...List.generate(
                        listEta.length,
                        (index) => RadioListTile(
                              value: index,
                              groupValue: _selectedValue,
                              onChanged: (value) {
                                setState(() {
                                  _selectedValue = value as int;
                                });
                              },
                              title: Text(listEta[index]),
                            )),
                    const Divider(),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          /* ElevatedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.print),
                            label: Text("Exporter"),
                          ), */
                          ElevatedButton.icon(
                            onPressed: () async {
                              switch (_selectedValue) {
                                case 0:
                                  await generateStockByDate(
                                      DateFormat('yyyy-MM-dd')
                                          .format(DateTime.now()));
                                  break;
                                case 1:
                                  if (articleId.isNotEmpty) {
                                    mvtStockByArticleF(articleId);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Veuillez choisir un article')));
                                  }
                                  break;
                                default:
                              }
                            },
                            icon: const Icon(Icons.print),
                            label: const Text("Imprimer"),
                          ),
                        ],
                      ),
                    )
                  ],
                )),
          ),
        ),
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const StockIndexPage()));
        },
        child: const Icon(Icons.arrow_back),
      ),
    );
  }

  Future<void> generateStockByDate(String dateStock) async {
    // Create Excel workbook

    var excel = Excel.createExcel();
    var arts = await stockCurrent(dateStock, depotId);
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];

    // Add some data to the sheet

    sheetObject.appendRow( [
      TextCellValue("Code barre"),
      TextCellValue("Désignation"),
      TextCellValue("Prix achat"),
      TextCellValue("Prix Vente"),
      TextCellValue("Stock"),
    ]);
    List.generate(
        arts.length,
        (index) => sheetObject.appendRow([
              TextCellValue(arts[index]['codeBar'].toString()),
              TextCellValue(arts[index]['designation'].toString()),
              TextCellValue(arts[index]['buy'].toString()),
              TextCellValue(arts[index]['seller'].toString()),
              TextCellValue(arts[index]['stock'].toString()),
            ]));

    // Save the Excel file
    writeFileExcel(excel,
        "invenatire-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx");
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document enregistré avec succès')));
  }

  Future<void> mvtStockByArticleF(String artId) async {
    // Create Excel workbook

    var excel = Excel.createExcel();
    var arts = await mvtStockByArticle(artId);
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Code barre : ${arts.first['codeBar']}"),
      TextCellValue("Article : ${arts.first['designation']}"),
    ]);
    sheetObject.appendRow( [
      TextCellValue("Numero"),
      TextCellValue("Date"),
      TextCellValue("Type"),
      TextCellValue("mvt_dtock"),
      TextCellValue("Stock"),
    ]);
    List.generate(
        arts.length,
        (index) => sheetObject.appendRow([
              TextCellValue(arts[index]['docNum'].toString()),
              TextCellValue(arts[index]['docDate'].toString()),
              TextCellValue(getDocument(arts[index]['type'])),
              TextCellValue(arts[index]['stock'].toString()),
              TextCellValue(arts[index]['stockProgressif'].toString()),
            ]));

    // Save the Excel file
    writeFileExcel(excel,
        "mvt-${arts.first['designation']}-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx");
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document enregistré avec succès')));
  }
}

//show docum
String getDocument(int typeDoc) {
  String desc = "";
  switch (typeDoc) {
    case 1:
      desc = "Achat";
      break;
    case 13:
      desc = "Bon de livraison";
      break;
    case 14:
      desc = "Retour achat";
      break;
    case 2:
      desc = "Vente";
      break;
    case 22:
      desc = "Bon de sortie";
      break;
    case 23:
      desc = "Retour vente";
      break;
    case 31:
      desc = "Entrée de stock";
      break;
    case 32:
      desc = "Sortie de stock";
      break;
    default:
      desc = "Aucun";
      break;
  }
  return desc;
}
