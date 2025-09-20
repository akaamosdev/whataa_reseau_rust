import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:whataa/components/dynamicdatasource.dart';
import 'package:whataa/controllers/export_service.dart';
import 'package:whataa/views/fournisseurs/etats/etat_mvt_fournisseur.dart';
import '../../controllers/constant_controller.dart';

// ignore: must_be_immutable
class DetailFournisseurPage extends StatefulWidget {
  String fournisseurId;
  DetailFournisseurPage({super.key, required this.fournisseurId});

  @override
  State<DetailFournisseurPage> createState() => _DetailFournisseurPageState();
}

class _DetailFournisseurPageState extends State<DetailFournisseurPage> {
  late Future<Map<String, dynamic>> fournisseur = getDetailFournisseur(widget.fournisseurId);
  late Future<List<Map<String, dynamic>>> mvtfournisseurs = getMvtDetailFournisseur(
    widget.fournisseurId,
  );
   final oCcy = NumberFormat("#,###.##", "fr");

  Row itemTable(String titre, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titre, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(width: 15),
        Text(value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Détail fournisseur",style: TextStyle(fontWeight: FontWeight.bold),),
        centerTitle: false,
        elevation: 5,
      ),
      body: FutureBuilder(
        future: fournisseur,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('${snapshot.error}');
          } else {
            var fournisseu = snapshot.data!;
            return SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 1.4,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                itemTable("Code :", fournisseu['code']),
                                itemTable(
                                  "Dénomination :",
                                  fournisseu['denomination'],
                                ),
                                itemTable(
                                  "N° de commerce :",
                                  fournisseu['nb_commerce'],
                                ),
                                itemTable(
                                  "N° contribuable :",
                                  fournisseu['nb_contribuable'],
                                ),
                                itemTable(
                                  "Adresse géographie:",
                                  fournisseu['address_phy'],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                itemTable(
                                  "Boite postale :",
                                  fournisseu['boite_postale'],
                                ),
                                itemTable(
                                  "Téléphone fixe :",
                                  fournisseu['phone_fix'],
                                ),
                                itemTable(
                                  "Téléphone mobile :",
                                  fournisseu['phone_mobil'],
                                ),
                                itemTable(
                                  "Adresse E-mail :",
                                  fournisseu['address_mail'],
                                ),
                                itemTable(
                                  "Crée le :",
                                  DateFormat(
                                    "dd/MM/yyyy HH:mm:s",
                                  ).format(DateTime.parse(fournisseu['created_at'])),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 1.4,
                        child: Column(
                          children: [
                            Divider(),
                            Container(
                              width: MediaQuery.of(context).size.width / 5,
                              decoration: BoxDecoration(
                                border: Border.all(),
                                borderRadius: BorderRadius.circular(7),
                                color: Colors.limeAccent,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Solde : ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    oCcy.format(fournisseu['solde']),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(),
                            SizedBox(
                              height: MediaQuery.of(context).size.height / 1.7,
                              width: double.infinity,
                              child: FutureBuilder(
                                future: mvtfournisseurs,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  } else if (snapshot.data == null) {
                                    return Text("Aucun mouvement");
                                  } else {
                                    var mvts = snapshot.data!;
                                    return Column(
                                      children: [
                                        Expanded(
                                          child: DynamicTable(data: mvts),
                                        ),
                                      ],
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed:
                                () async => ExportService.exportToExcel(
                                  await mvtfournisseurs,
                                  fournisseu['denomination'] +
                                      DateFormat(
                                        '-yyyy-MM-dd-HH-mm-ss',
                                      ).format(DateTime.now()),
                                  context,
                                  'Rapport des mouvements de : '+ fournisseu['denomination']
                                ),
                            child: Text("Export Excel"),
                          ),
                          SizedBox(width: 10),
                          ElevatedButton(
                            onPressed:(){
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (builder) => EtatMvtFournisseurPDF(
                                        mvtclient: mvtfournisseurs,
                                        titre:
                                            'Rapport des mouvements de : ' +
                                            fournisseu['denomination'],
                                      ),
                                ),
                              );
                            },
                            child: Text("Export PDF"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
