import 'package:whataa/api/helper_function.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/message_constant.dart';
import 'package:whataa/models/article/article.dart';
import 'package:whataa/models/article/famille.dart';
import 'package:whataa/models/article/sous_famille.dart';
import 'package:whataa/views/articles/bar_code.dart';
import 'package:whataa/views/articles/create.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  late Future<List<Map<String, dynamic>>> _articles;
  int pageNumber = 1;
  int pageSize = 25;
  int dataLenght = 0;
  bool loading = false;
  String depotId = "";
  List<Map<String, dynamic>> depots = [
    {'id': '', 'name': 'Dépôt de stockage'},
  ];
  Future<void> _loadData() async {
    int ofset = (pageNumber - 1) * pageSize;
    setState(() {
      _articles = articlePaginate(offset: ofset,search: '', depotId: depotId);
    });
  }

  @override
  void initState() {
    super.initState();
    getDepots();
    _loadData();
  }

  getDepots() async {
    var deps = await depotAllByDefaut();
    setState(() {
      depots.addAll(deps);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void searchArticle(String value) async {
    setState(() {
      _articles =articlePaginate(offset: 0,search:value, depotId: depotId);
    });
  }

  //
  Future<void> copyAssetFile(String assetPath, String filename) async {
    // Load the file from the assets directory
    ByteData data = await rootBundle.load(assetPath);
    List<int> bytes = data.buffer.asUint8List();

    // Get the app's document directory to save the file
    Directory dir = await getApplicationDocumentsDirectory();
    File file = File('${dir.path}/$filename');

    // Write the file
    await file.writeAsBytes(bytes);
  }

  void getExcelFile(BuildContext context) async {
    FilePickerResult? pickedFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      allowMultiple: false,
    );
    setState(() {
      loading = true;
    });
    try {
      if (pickedFile != null) {
        var path = pickedFile.files.first.path;
        final file = File(path!);
       var resp_import= await uploadExcel(file);
       if (resp_import.data!=null) {
         msgScafold(context, resp_import.data.toString());
       }else{
        msgScafold(context, resp_import.error.toString());
       }

      }
    } catch (e) {
      print(e.toString());
    }
    setState(() {
      loading = false;
    });
    Navigator.of(context).pushNamed('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pushNamed('/dashboard'),
          icon: const Icon(Icons.arrow_back),
        ),
        automaticallyImplyLeading: false,
        elevation: 5,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/famille');
                },
                icon: const Icon(Icons.add),
                label: const Text('Famille'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/sous-famille');
                },
                icon: const Icon(Icons.add),
                label: const Text('Sous famille'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/marque');
                },
                icon: const Icon(Icons.add),
                label: const Text('Marques'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/unite');
                },
                icon: const Icon(Icons.add),
                label: const Text('Conditionnements'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(Colors.orangeAccent),
                ),
                onPressed: () {
                  exportArticle();
                },
                icon: const Icon(Icons.file_download),
                label: const Text('Export Stock'),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(
                  Colors.deepPurpleAccent,
                ),
              ),
              onPressed: () {
                // uploadNextData(context);
                getExcelFile(context);
              },
              icon: const Icon(Icons.upload_file, color: Colors.white),
              label: const Text(
                'Importer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'Liste des articles',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              value: depotId,
                              items:
                                  depots
                                      .map(
                                        (depot) => DropdownMenuItem<String>(
                                          value: depot['id'],
                                          child: Text(depot['name']),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (String? value) {
                                setState(() {
                                  depotId = value!;
                                });
                                _loadData();
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            onChanged: (value) {
                              searchArticle(value);
                            },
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
                    Expanded(
                      child: SingleChildScrollView(
                        child: FutureBuilder<List<Map<String, dynamic>>>(
                          future:
                              _articles, // Assuming _articles is a Future<List<Map<String, dynamic>>>
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            } else if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            } else if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const Text('Aucune donnée disponible');
                            } else {
                              dataLenght = snapshot.data!.length;
                              return DataTable(
                                columnSpacing: 35,
                                columns: const [
                                  DataColumn(label: Text('Famille')),
                                  DataColumn(label: Text('Code')),
                                  DataColumn(label: Text('Code barre')),
                                  DataColumn(label: Text('Designation')),
                                  DataColumn(label: Text('Prix Achat ')),
                                  DataColumn(label: Text('Prix Vente ')),
                                  DataColumn(label: Text('Stock ')),
                                  DataColumn(label: Text('Action')),
                                ],
                                rows:
                                    snapshot.data!.map((article) {
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text('${article['famille'] ?? ""}'),
                                          ),
                                          DataCell(
                                            Text('${article['code'] ?? ""}'),
                                          ),
                                          DataCell(
                                            Text(
                                              '${article['code_bar'] ?? ""}',
                                            ),
                                          ),
                                          DataCell(
                                            Text('${article['name'] ?? ""}'),
                                          ),
                                          DataCell(
                                            Text(
                                              '${article['price_buy'] ?? ""}',
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              '${article['price_seller'] ?? ""}',
                                            ),
                                          ),
                                          DataCell(
                                            Text('${article['stock_mvt'] ?? ""}'),
                                          ),
                                          DataCell(
                                            Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.qr_code,
                                                    color: Colors.black,
                                                  ),
                                                  onPressed: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder:
                                                            (
                                                              _,
                                                            ) => GenerateBarCode(
                                                              articleData: [
                                                                article['code_bar'],
                                                                article['name'],
                                                                article['price_seller'],
                                                              ],
                                                            ),
                                                      ),
                                                    );
                                                  },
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
                                                                CreateArticle(
                                                                  article:
                                                                      article,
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
                                                  onPressed: () async {
                                                    confirmeTable(
                                                      context,
                                                      "articles",
                                                      article['id'],
                                                      _loadData,
                                                    );
                                                    /*  if (article['nb_ligne'] == 0) {
                                          confirmeTable(context, "articles",
                                              article['id'], _loadData);
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      "Désolé cet article ne peut pas être supprimer veuillez supprimer ces documents")));
                                        } */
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
                              _loadData();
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
                              _loadData();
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
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink.shade100,
        onPressed: () {
          Navigator.of(context).pushNamed('/create/produit');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget textField(TextEditingController controller, String name, int flex) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  void exportArticle() async {
    // Create Excel workbook
    var excel = Excel.createExcel();
    // Add a sheet
    Sheet sheetObject = excel['Sheet1'];
    List<Map<String, dynamic>> arts = await exportArticleStock(depotId);

    // Add some data to the sheet

    sheetObject.appendRow([
      TextCellValue("Famille"),
      TextCellValue("Code barre"),
      TextCellValue("Désignation"),
      TextCellValue("Prix Achat"),
      TextCellValue("Prix Vente"),
      TextCellValue("Stock"),
    ]);
    List.generate(
      arts.length,
      (index) => sheetObject.appendRow([
        TextCellValue(arts[index]['famille'].toString()),
        TextCellValue(arts[index]['code_bar']),
        TextCellValue(arts[index]['name'].toString()),
        TextCellValue(arts[index]['price_buy'].toString()),
        TextCellValue(arts[index]['price_seller'].toString()),
        TextCellValue(arts[index]['stock'].toString()),
      ]),
    );

    // Save the Excel file
    writeFileExcel(
      excel,
      "liste-article-${DateTime.now().toString().replaceAll(" ", '-').replaceAll(".", '-').replaceAll(":", "-")}.xlsx",
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document enregistré avec succès')),
    );
  }
}
