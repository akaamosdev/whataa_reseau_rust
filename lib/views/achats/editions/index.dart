import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/views/achats/editions/excel_export.dart';
import 'package:whataa/views/achats/editions/export/achat_by_article.dart';
import 'package:whataa/views/achats/editions/export/dette_fournisseur.dart';
import 'package:whataa/views/achats/editions/export/facture_fournisseur.dart';
import 'package:whataa/views/achats/editions/export/reglement_fournisseur.dart';
import 'package:flutter/material.dart';

class EditionAchatPage extends StatefulWidget {
  const EditionAchatPage({super.key});

  @override
  State<EditionAchatPage> createState() => _EditionAchatPageState();
}

class _EditionAchatPageState extends State<EditionAchatPage> {
  List<Map<String, dynamic>> fournisseurs = [
    {'id': '', 'denomination': 'Choisir'},
  ];
  TextEditingController dateDebut = TextEditingController();
  TextEditingController dateEnd = TextEditingController();
  List<String> listEta = [
    "Cumul des achats par produit sur une période",
    "Cumul des factures achats sur une période",
    "Cumul des reglements fournisseurs sur une période",
    "Cumul des dettes fournisseurs ",
  ];
  int _selectedValue = 0;
  String table = "fournisseurs";
  String date_english_start = "", fournisseur_id = "";
  String date_english_end = "";
  void loadData() async {
    var fours = await constantAll(table: table);
    setState(() {
      fournisseurs.addAll(fours);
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
            '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-'
            '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
        dateDebut.text =
            '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
      });
    }
  }

  Future<void> _selectDateEnd() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      //locale: const Locale('fr', 'FR'), // Set the locale to French
    );
    if (picked != null) {
      getDateCreation(picked);
    }
  }

  void getDateCreation(DateTime picked) async {
    setState(() {
      selectedDate = picked;

      date_english_end =
          '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-'
          '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';

      dateEnd.text =
          '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
    });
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
            height: MediaQuery.of(context).size.width / 2.5,
            width: MediaQuery.of(context).size.width / 2.5,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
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
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: TextFormField(
                            controller: dateEnd,
                            decoration: InputDecoration(
                              labelText: "Date de fin",
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () {
                                  _selectDateEnd();
                                },
                              ),
                            ),
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        label: Text("fournisseurs"),
                        border: OutlineInputBorder(),
                      ),
                      value: fournisseur_id,
                      onChanged: (String? newValue) async {
                        setState(() {
                          fournisseur_id = newValue!;
                        });
                      },
                      validator:
                          (value) =>
                              (value == "") ? 'Champ obligatoire ' : null,
                      items:
                          fournisseurs
                              .map<DropdownMenuItem<String>>(
                                (Map<String, dynamic> item) =>
                                    DropdownMenuItem<String>(
                                      value: item['id'].toString(),
                                      child: Text('${item['denomination']}'),
                                    ),
                              )
                              .toList(),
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
                    ),
                  ),
                  Divider(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          onPressed: () {
                            if ((date_english_start.isNotEmpty &&
                                date_english_end.isNotEmpty)|| _selectedValue==3) {
                              achatExcel(
                                _selectedValue,
                                context,
                                date_english_start,
                                date_english_end,
                                fournisseur_id,
                              );
                            } else {
                              msgScalfold(context, "Veuillez choisir une période svp");
                            }
                          },
                          icon: Icon(Icons.download, color: Colors.white),
                          label: Text(
                            "Exporter Excel",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            if (date_english_start.isNotEmpty &&
                                date_english_end.isNotEmpty) {
                              switch (_selectedValue) {
                                case 0:
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (_) => AchatBuyProductPdf(
                                            startDate: date_english_start,
                                            endDate: date_english_end,
                                          ),
                                    ),
                                  );
                                  break;
                                case 1:
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (_) => AchatFacturePdf(
                                            startDate: date_english_start,
                                            endDate: date_english_end,
                                            fournisseurId: fournisseur_id,
                                          ),
                                    ),
                                  );
                                  break;
                                case 2:
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (_) => ReglementFournisseurPdf(
                                            dateDebut: date_english_start,
                                            dateEnd: date_english_end,
                                            fournisseurId: fournisseur_id,
                                          ),
                                    ),
                                  );
                                  break;

                                case 3:
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (builder) => DetteFournisseurPdf(
                                            startDate: date_english_start,
                                            endDate: date_english_end,
                                          ),
                                    ),
                                  );
                                  break;
                                default:
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Veuillez choisir une période svp',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.print),
                          label: const Text("Imprimer"),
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
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed("/achats");
        },
        child: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _itemContainer(String nbPaye, String title, Function onTap) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
      ),
      child: GestureDetector(
        onTap: () => onTap(),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.document_scanner, size: 50),
                Text(
                  nbPaye,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(title, style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
