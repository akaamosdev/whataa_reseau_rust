import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/function_api.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/articles/sous_famille.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/article/article.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
//import 'package:image_picker/image_picker.dart';

class CreateArticle extends StatefulWidget {
  final Map<String, dynamic> article;
  CreateArticle({super.key, required this.article});

  @override
  State<CreateArticle> createState() => _CreateArticleState();
}

class _CreateArticleState extends State<CreateArticle> {
  final bool _loading = false;

  final List<Map<String, dynamic>> _articles = [];
  String _id = '', sous_famille = 'sous_familles', familleId = "";
  String sousFamilleId = "", marqueId = '', uniteId = '';
  late List<Map<String, dynamic>> familles = [
    {'name': 'Choisir', "id": ""},
  ];
  late List<Map<String, dynamic>> sous_familles = [
    {'name': 'Choisir', "id": ""},
  ];
  late List<Map<String, dynamic>> marques = [
    {'name': 'Choisir', "id": ""},
  ];
  late List<Map<String, dynamic>> unites = [
    {'name': 'Choisir', "id": ""},
  ];
  String? imageProd;
  String articleId = '';
  String? imageEdit = "";
  int isStock = 1;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController code = TextEditingController();
  TextEditingController codeBarre = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController priceAchat = TextEditingController();
  TextEditingController priceVente = TextEditingController();
  TextEditingController stockInitial = TextEditingController();
  TextEditingController alertStock = TextEditingController();

  Future<void> _loadData() async {
    var famil = await getParams('familles');
    var marque = await getParams('marques');
    var unite = await getParams('unites');
    var sousF = await sousFamilleAByFamille(famil.first['id']);
    var cod = await lastIdTable('articles', 'ART');
    if (widget.article.isNotEmpty) {
      setState(() {
        familles.addAll(famil);
        marques.addAll(marque);
        unites.addAll(unite);

        editDatas();
      });
    } else {
      setState(() {
        familles.addAll(famil);
        marques.addAll(marque);
        unites.addAll(unite);
        sous_familles.addAll(sousF);
        alertStock.text = '5';
        stockInitial.text = '0';
        code.text = cod;
        familleId = famil.first['id'];
        sousFamilleId = sousF.first['id'];
        marqueId = marque.first['id'];
        uniteId = unite.first['id'];
      });
    }
  }

  void editDatas() async {
    final article = widget.article;
    var sousF = await sousFamilleAByFamille(article['famille_id']!);

    setState(() {
      sous_familles.addAll(sousF);
      sousFamilleId = article['sous_famille_id'];
      code.text = article['code']!;
      codeBarre.text = article['code_bar']!;
      name.text = article['name']!;
      familleId = article['famille_id'];
      imageEdit = article['image'] ?? Uint8List(0);

      marqueId = article['marque_id'];
      uniteId = article['unite_id'];
      stockInitial.text = article['stock'].toString();
      alertStock.text = article['alert_stock'].toString();
      priceAchat.text = article['price_buy'].toString();
      priceVente.text = article['price_seller'].toString();
    });
  }

  uploadImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'svg', 'jpeg'],
    );

    if (result != null) {
      PlatformFile file = result.files.first;

      setState(() {
        imageProd = file.path;
      });
    } else {
      // User canceled the picker
    }
  }

  void storeArticle() async {
    var article = Article(
      id: widget.article.isEmpty ? const Uuid().v4() : widget.article['id'],
      code: code.text,
      code_bar: codeBarre.text,
      name: name.text,
      sous_famille_id: sousFamilleId,
      marque_id: marqueId,
      unite_id: uniteId,
      boutique_id: await getBoutiqueId(),
      is_stock: isStock,
      image: "",
      alert_stock: double.tryParse(alertStock.text),
      price_buy: double.tryParse(priceAchat.text),
      price_seller: double.tryParse(priceVente.text),
      stock: double.tryParse(stockInitial.text),
      synchronise: 0,
    );

    ApiResponse response = ApiResponse();
    if (widget.article.isEmpty) {
      response = await articleInsert(article);

      /*  if (stockInitial.text != '0' && isStock == 1) {
        storeStock(
          article.id!,
          double.parse(stockInitial.text),
          double.tryParse(priceAchat.text)!,
          double.tryParse(priceVente.text)!,
        );
      } */
    
    } else {
      response = await articleUpdate(article);
    }
   // print(response.error)
    if (response.error == null) {
      imageProd != null ? await saveImage(File(imageProd!)) : imageEdit;
      if (imageProd != null) {
        await uploadImageSend(File(imageProd!), article.id!, "articles");
      }
    }

    if (response.data != null) {
      msgScalfold(context, response.data.toString());
    } else {
      msgScalfold(context, response.error.toString());
    }
    Navigator.of(context).pushNamed('/product');
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg-naturel-03.jpg"),
            fit: BoxFit.cover,
            opacity: 1,
          ),
        ),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            width: MediaQuery.of(context).size.width / 1.8,
            height: MediaQuery.of(context).size.height / 1.2,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height:
                          (imageProd != null || imageEdit!.isNotEmpty)
                              ? 100
                              : 0,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: Colors.black12),
                        color: Colors.grey.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          (imageProd != null || imageEdit!.isNotEmpty)
                              ? (widget.article.isNotEmpty &&
                                      imageEdit!.isNotEmpty)
                                  ? Image.network("$domain${imageEdit!}")
                                  : Image.file(File(imageProd!))
                              : const SizedBox(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        textField(code, 'Code', 1),
                        textField(codeBarre, 'Code barre', 1),
                        IconButton(
                          onPressed: () {
                            codeBarre.text = "";
                            for (var i = 0; i < 13; i++) {
                              codeBarre.text += Random().nextInt(10).toString();
                            }
                            setState(() {});
                          },
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    Row(children: [textField(name, 'Désignation', 1)]),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              decoration: inputDecoDrop('Familles'),
                              value: familleId,
                              onChanged: (String? newValue) async {
                                var sousF = await sousFamilleAByFamille(
                                  newValue!,
                                );
                                setState(() {
                                  sous_familles = [
                                    {'id': "", 'name': "Choisir"},
                                  ];
                                  sousFamilleId = "";
                                  sous_familles.addAll(sousF);
                                  familleId = newValue;
                                });
                              },
                              validator:
                                  (value) =>
                                      (value! == '')
                                          ? 'Champ obligatoire '
                                          : null,
                              items:
                                  familles.map((Map<String, dynamic> entry) {
                                    return DropdownMenuItem<String>(
                                      value: entry['id'] ?? "",
                                      child: Text(entry['name'] ?? ""),
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              decoration: inputDecoDrop('Sous Familles'),
                              value: sousFamilleId,
                              onChanged: (String? newValue) async {
                                setState(() {
                                  sousFamilleId = newValue!;
                                });
                              },
                              validator:
                                  (value) =>
                                      (value! == '')
                                          ? 'Champ obligatoire '
                                          : null,
                              items:
                                  sous_familles.map((
                                    Map<String, dynamic> entry,
                                  ) {
                                    return DropdownMenuItem<String>(
                                      value: entry['id'] ?? "",
                                      child: Text(entry['name'] ?? ""),
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              decoration: inputDecoDrop('Marques'),
                              value: marqueId,
                              onChanged: (String? newValue) {
                                setState(() {
                                  marqueId = newValue!;
                                });
                              },
                              validator:
                                  (value) =>
                                      (value! == '')
                                          ? 'Champ obligatoire '
                                          : null,
                              items:
                                  marques.map((Map<String, dynamic> entry) {
                                    return DropdownMenuItem<String>(
                                      value: entry['id'] ?? "",
                                      child: Text(entry['name'] ?? ""),
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<String>(
                              decoration: inputDecoDrop('Unités'),
                              value: uniteId,
                              onChanged: (String? newValue) {
                                setState(() {
                                  uniteId = newValue!;
                                });
                              },
                              validator:
                                  (value) =>
                                      (value! == '')
                                          ? 'Champ obligatoire '
                                          : null,
                              items:
                                  unites.map((Map<String, dynamic> entry) {
                                    return DropdownMenuItem<String>(
                                      value: entry['id'] ?? "",
                                      child: Text(entry['name'] ?? ""),
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        textDigitalOnly(priceAchat, 'Prix d\'achat', 1),
                        textDigitalOnly(priceVente, 'Prix de vente', 1),
                      ],
                    ),
                    Row(
                      children: [
                        textDigitalOnly(
                          stockInitial,
                          'Stock initial',
                          1,
                          isDisabled:
                              widget.article.isNotEmpty
                                  ? true
                                  : isStock == 0
                                  ? true
                                  : false,
                        ),
                        textDigitalOnly(alertStock, 'Alert Stock', 1),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 25),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                uploadImage();
                              },
                              icon: const Icon(Icons.image),
                              label: const Text('Choisir une image'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3.5,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: RadioListTile<int>(
                              groupValue: isStock,
                              value: 1,
                              title: Text("Avec stock"),
                              onChanged: (int? value) {
                                setState(() {
                                  isStock = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<int>(
                              groupValue: isStock,
                              value: 0,
                              title: Text("Pas de stock"),
                              onChanged: (int? value) {
                                setState(() {
                                  isStock = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushNamed('/product');
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Fermer'),
                          ),
                          ElevatedButton.icon(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(
                                Colors.green,
                              ),
                            ),
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                if (widget.article.isNotEmpty &&
                                    (await verifyExists(
                                      'articles',
                                      'code_bar',
                                      codeBarre.text,
                                    ))) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Cet article existe existe déja',
                                      ),
                                    ),
                                  );
                                } else {
                                  storeArticle();
                                }
                              }
                            },
                            icon: const Icon(Icons.check, color: Colors.white),
                            label: const Text(
                              'Valider',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget textField(
    TextEditingController controller,
    String name,
    int flex, {
    TextInputType type = TextInputType.name,
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget textDigitalOnly(
    TextEditingController controller,
    String name,
    int flex, {
    bool required = true,
    bool isDisabled = false,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          readOnly: isDisabled,
          validator:
              (value) =>
                  (value!.isEmpty && required)
                      ? 'Ce champs est obligatore'
                      : null,
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(
                r'^\d*\.?\d{0,2}',
              ), // autorise les doubles avec 2 décimales max
            ),
          ],
          decoration: InputDecoration(
            hintText: '',
            label: Text(name),
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
