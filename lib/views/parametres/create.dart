import 'dart:io';
import 'dart:typed_data';

import 'package:whataa/api/function_api.dart';
import 'package:whataa/components/widget.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/dashboard.dart';
import 'package:whataa/models/compagny.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
//import 'package:image_picker/image_picker.dart';

class CreateCompagnyPage extends StatefulWidget {
  String compagnyId;
  CreateCompagnyPage({super.key, required this.compagnyId});

  @override
  State<CreateCompagnyPage> createState() => _CreateCompagnyPageState();
}

class _CreateCompagnyPageState extends State<CreateCompagnyPage> {
  final bool _loading = false;
  final List<Map<String, dynamic>> _articles = [];
  String _id = '', familleId = "";
  int statutJuridique = 0;
  String marqueId = '', uniteId = '';
  late List<Map<String, dynamic>> familles = [
    {'': 'Choisir'}
  ];
  final Map<int, String> sous_familles = {
    0: 'Choisir',
    1: 'SAS',
    2: 'SARL',
    3: 'Entreprise Individuelle'
  };
  late List<Map<String, dynamic>> marques = [
    {'': 'Choisir'}
  ];
  late List<Map<String, dynamic>> unites = [
    {'': 'Choisir'}
  ];
  String? imageProd;
  String imageEdit = "";

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController raisonSocial = TextEditingController();
  TextEditingController abreviation = TextEditingController();
  TextEditingController dateCreation = TextEditingController();
  TextEditingController capitalSocial = TextEditingController();
  TextEditingController nbContribuable = TextEditingController();
  TextEditingController nb_commerce = TextEditingController();
  TextEditingController responsable = TextEditingController();
  TextEditingController secteur_act = TextEditingController();
  TextEditingController address_phy = TextEditingController();
  TextEditingController phone_fix = TextEditingController();
  TextEditingController phone_mobil = TextEditingController();
  TextEditingController taux_tva = TextEditingController();
  TextEditingController taux_airsi = TextEditingController();
  TextEditingController address_mail = TextEditingController();
  TextEditingController tva = TextEditingController();
  TextEditingController airsi = TextEditingController();
  String _date_english_creat = "";
  int saleNegative = 0;
  // ignore: unnecessary_new
  final formatDate = new MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  Future<void> _loadData() async {
    if (widget.compagnyId != '') {
      editDatas();
    } else {}
  }

  DateTime selectedDate = DateTime.now();

  Future<void> _selectDateCreat() async {
    final DateTime? picked = await showDatePicker(
      //locale: const Locale('fr'),
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
      //locale: const Locale('fr', 'FR'), // Set the locale to French
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _date_english_creat =
            '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-' '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
        dateCreation.text =
            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
      });
    }
  }

  void editDatas() async {
    var comp = await constantById('compagnies', widget.compagnyId);

    setState(() {
      raisonSocial.text = comp['denomination'];
      abreviation.text = comp['cigle'];
      dateCreation.text = comp['date_created'];
      capitalSocial.text = comp['capital_so'];
      statutJuridique = int.parse(comp['statut_juridique_id'].toString());
      nbContribuable.text = comp['nb_contribuable'];
      nb_commerce.text = comp['nb_commerce'];
      secteur_act.text = comp['secteur_act'];
      responsable.text = comp['responsable'];
      address_phy.text = comp['address_phy'];
      phone_fix.text = comp['phone_fix'];
      phone_mobil.text = comp['phone_mobil'];
      tva.text = comp['taux_tva'].toString();
      airsi.text = comp['taux_airsi'].toString();
      address_mail.text = comp['address_mail'];
      imageEdit = comp['logo'];
      saleNegative = comp['sale_negative'];
    });
  }

  uploadImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'svg', 'jpeg']);

    if (result != null) {
      PlatformFile file = result.files.first;

      setState(() {
        imageProd = file.path;
      });
    } else {
      // print('object');
    }
  }

  void store() async {
    var comp = Compagny(
      id: widget.compagnyId.isNotEmpty ? widget.compagnyId : Uuid().v4(),
      denomination: raisonSocial.text,
      cigle: abreviation.text,
      date_created: _date_english_creat,
      capital_so: capitalSocial.text,
      statut_juridique_id: statutJuridique,
      nb_contribuable: nbContribuable.text,
      nb_commerce: nbContribuable.text,
      secteur_act: secteur_act.text,
      responsable: responsable.text,
      address_phy: address_phy.text,
      phone_fix: phone_fix.text,
      phone_mobil: phone_mobil.text,
      taux_tva: double.tryParse(tva.text),
      taux_airsi: double.tryParse(airsi.text),
      address_mail: address_mail.text,
      logo: imageProd != null ? await saveImage(File(imageProd!)) : imageEdit,
      synchronise: 0,
      sale_negative: saleNegative,
    );
    int statut;
    if (widget.compagnyId.isEmpty) {
      statut = await constantInsert(comp, 'compagnies');
    } else {
      statut = await constantUpdate(comp, 'compagnies');
    }
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setStringList("compagny",
        [comp.id!, comp.taux_tva.toString(), comp.taux_airsi.toString()]);
    await pref.setInt("saleNegative", saleNegative);
    await pref.setString("devise", comp.capital_so!);

    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Information enregistré avec succès')));
    Navigator.of(context).pushNamed("/dashboard");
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
              opacity: 1),
        ),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            width: MediaQuery.of(context).size.width / 1.5,
            height: MediaQuery.of(context).size.height,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                          border: Border.all(width: 1, color: Colors.black12),
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10)),
                      child: (imageProd != null)
                          ? Image.file(File(imageProd!))
                          : (imageEdit.isNotEmpty)
                              ? Image.file(File(imageEdit))
                              : const SizedBox(),
                    ),
                    Row(
                      children: [
                        textField(raisonSocial, 'Raison social', 2,
                            required: true),
                        textField(abreviation, 'Abreviation', 1,
                            required: true),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DropdownButtonFormField<int>(
                              decoration: inputDecoDrop('Statut juridique'),
                              value: statutJuridique,
                              onChanged: (int? newValue) async {
                                setState(() {
                                  statutJuridique = newValue!;
                                });
                              },
                              validator: (value) => (value == 0)
                                  ? 'Champ obligatoire'
                                  : null, // Corrected validator
                              items: sous_familles.entries
                                  .map((MapEntry<int, String> entry) {
                                return DropdownMenuItem<int>(
                                  value: entry.key,
                                  child: Text(entry.value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                              controller: dateCreation,
                              keyboardType: TextInputType.datetime,
                              validator: (value) => (value!.isEmpty)
                                  ? 'Ce champs est obligatore'
                                  : null,
                              onChanged: (value) {},
                              decoration: InputDecoration(
                                  suffixIcon: IconButton(
                                      onPressed: () {
                                        _selectDateCreat();
                                      },
                                      icon: Icon(Icons.calendar_month)),
                                  hintText: '',
                                  label: Text('Date de création'),
                                  border: OutlineInputBorder()),
                            ),
                          ),
                        ),
                        //  textField(dateCreation, 'Date création', 1, format: true),
                      ],
                    ),
                    Row(
                      children: [
                        textField(capitalSocial, 'Votre Devise', 1),
                        textField(nbContribuable, 'N°C Contribuable', 1),
                      ],
                    ),
                    Row(
                      children: [
                        textField(nb_commerce, 'N°R. Commerce', 1),
                        textField(responsable, 'Représentant légale', 1),
                      ],
                    ),
                    Row(
                      children: [
                        textField(secteur_act, 'Secteur d\'activité', 1),
                      ],
                    ),
                    Row(
                      children: [
                        textField(phone_fix, 'Téléphone Fixe', 1),
                        textField(phone_mobil, 'Téléphone Mobile', 1),
                      ],
                    ),
                    Row(
                      children: [
                        textField(address_phy, 'Adresse physique', 2),
                      ],
                    ),
                    Row(
                      children: [
                        textField(address_mail, 'Adresse Mail', 1),
                        Expanded(
                            child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              uploadImage();
                            },
                            icon: const Icon(
                              Icons.image,
                            ),
                            label: Text('Choisir votre logo'),
                          ),
                        ))
                      ],
                    ),
                    Row(
                      children: [
                        textField(tva, 'TVA (%)', 1, required: true),
                        textField(airsi, 'AIRSI (%)', 1, required: true),
                        Expanded(
                            child: Column(
                          children: [
                            RadioListTile<int>(
                              groupValue: saleNegative,
                              value: 0,
                              title: Text("Pas de vente négative"),
                              onChanged: (int? value) {
                                setState(() {
                                  saleNegative = value!;
                                });
                              },
                            ),
                            RadioListTile<int>(
                              groupValue: saleNegative,
                              value: 1,
                              title: Text("Autorisé la vente négative"),
                              onChanged: (int? value) {
                                setState(() {
                                  saleNegative = value!;
                                });
                              },
                            ),
                          ],
                        ))
                      ],
                    ),
                    Divider(),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => Dashboard()));
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Fermer'),
                          ),
                          ElevatedButton.icon(
                            style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.all(Colors.green)),
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                store();
                              }
                            },
                            icon: const Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Valider',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget textField(TextEditingController controller, String name, int flex,
      {TextInputType type = TextInputType.name,
      bool required = false,
      bool isDisabled = false,
      bool format = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: TextFormField(
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          inputFormatters: format ? [formatDate] : [],
          validator: (value) =>
              (value!.isEmpty && required) ? 'Ce champs est obligatore' : null,
          decoration: InputDecoration(
              hintText: format ? "08/02/2024" : '',
              label: Text(name),
              border: OutlineInputBorder()),
        ),
      ),
    );
  }

  Widget textDigitalOnly(
      TextEditingController controller, String name, int flex,
      {bool required = true, bool isDisabled = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          readOnly: isDisabled,
          validator: (value) =>
              (value!.isEmpty && required) ? 'Ce champs est obligatore' : null,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
              hintText: '', label: Text(name), border: OutlineInputBorder()),
        ),
      ),
    );
  }
}
