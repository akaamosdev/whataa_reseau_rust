import 'package:whataa/controllers/client_controller.dart';
import 'package:whataa/views/tresoreries/export_excel.dart';
import 'package:whataa/views/tresoreries/exports/ca.dart';
import 'package:whataa/views/tresoreries/exports/expensive.dart';
import 'package:whataa/views/tresoreries/exports/mvt_caisse.dart';
import 'package:whataa/views/ventes/exports/creance_client.dart';
import 'package:whataa/views/ventes/exports/list_facture_impayer.dart';
import 'package:whataa/views/ventes/exports/reglement-listing.dart';
import 'package:flutter/material.dart';

class EditionTresoreriePage extends StatefulWidget {
  const EditionTresoreriePage({super.key});

  @override
  State<EditionTresoreriePage> createState() => _EditionTresoreriePageState();
}

class _EditionTresoreriePageState extends State<EditionTresoreriePage> {
  List<Map<String, dynamic>> caisses = [
    {'id': '', 'name': 'Choisir'},
  ];
  TextEditingController dateDebut = TextEditingController();
  TextEditingController dateEnd = TextEditingController();
  List<String> listEta = [
    "Cumul du chiffre d'affaire sur une période",
    "Cumul des mouvements de caisse sur une période",
    "Cumul des dépenses sur une période",
  ];
  int _selectedValue = 0;
  String date_english_start = "", caisse_id = "";
  String date_english_end = "";
  void loadData() async {
    var caiss = await caisseAll();
    setState(() {
      caisses.addAll(caiss);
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
                        label: Text("Caisses"),
                        border: OutlineInputBorder(),
                      ),
                      value: caisse_id,
                      onChanged: (String? newValue) async {
                        setState(() {
                          caisse_id = newValue!;
                        });
                      },
                      validator:
                          (value) =>
                              (value == "") ? 'Champ obligatoire ' : null,
                      items:
                          caisses
                              .map<DropdownMenuItem<String>>(
                                (Map<String, dynamic> item) =>
                                    DropdownMenuItem<String>(
                                      value: item['id'].toString(),
                                      child: Text('${item['name']}'),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(onPressed: ()async{
                        if (date_english_start.isNotEmpty&&date_english_end.isNotEmpty) {
                           switch (_selectedValue) {
                          case 0:
                             exportCAExcel(context,date_english_start,date_english_end);
                            break;
                            case 1:
                             exportMvtCaisseExcel(context,date_english_start,date_english_end,caisse_id);
                            break;
                             case 2:
                             exportMvtDepenseExcel(context,date_english_start,date_english_end,caisse_id);
                            break;
                          default:
                        }
                        }
                        
                      }, label: Text("Export Excel"),icon: Icon(Icons.download),),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                if ((date_english_start.isNotEmpty &&
                                    date_english_end.isNotEmpty)) {
                                  switch (_selectedValue) {
                                    case 0:
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (builder) => CAPeriode(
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
                                              (_) => MvtCaissePdf(
                                                startDate: date_english_start,
                                                endDate: date_english_end,
                                                caisseId: caisse_id,
                                              ),
                                        ),
                                      );
                                      break;
                                    case 2:
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (_) => MvtDepensePdf(
                                                startDate: date_english_start,
                                                endDate: date_english_end,
                                              ),
                                        ),
                                      );
                                      break;
                                    case 3:
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (_) => ReglementClientEdition(
                                                dateDebut: date_english_start,
                                                dateEnd: date_english_end,
                                                clientId: caisse_id,
                                              ),
                                        ),
                                      );
                                      break;
                                    case 4:
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (_) => ListFactureImpayer(
                                                startDate: date_english_start,
                                                endDate: date_english_end,
                                                clientId: caisse_id,
                                              ),
                                        ),
                                      );
                                      break;
                                    case 5:
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (builder) => CreanceClientPdf(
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
                              icon: const Icon(Icons.download),
                              label: const Text("Exporter PDF"),
                            ),
                          ],
                        ),
                      ),
                    ],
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
          Navigator.of(context).pop();
        },
        child: const Icon(Icons.arrow_back),
      ),
    );
  }
}
