import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:whataa/components/dynamicdatasource.dart';
import 'package:whataa/controllers/export_service.dart';
import 'package:whataa/views/clients/etats/etat_mvt_client.dart';
import '../../controllers/constant_controller.dart';

class DetailCilentPage extends StatefulWidget {
  String clientId;
  DetailCilentPage({super.key, required this.clientId});

  @override
  State<DetailCilentPage> createState() => _DetailCilentPageState();
}

class _DetailCilentPageState extends State<DetailCilentPage> {
  late Future<Map<String, dynamic>> client = getDetailClient(widget.clientId);
  late Future<List<Map<String, dynamic>>> mvtclients = getMvtDetailClients(
    widget.clientId,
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
        title: Text("Détail client"),
        centerTitle: false,
        elevation: 5,
      ),
      body: FutureBuilder(
        future: client,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('${snapshot.error}');
          } else {
            var clien = snapshot.data!;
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
                                itemTable("Code :", clien['code']),
                                itemTable(
                                  "Dénomination :",
                                  clien['denomination'],
                                ),
                                itemTable(
                                  "N° de commerce :",
                                  clien['nb_commerce'],
                                ),
                                itemTable(
                                  "N° contribuable :",
                                  clien['nb_contribuable'],
                                ),
                                itemTable(
                                  "Adresse géographie:",
                                  clien['address_phy'],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                itemTable(
                                  "Boite postale :",
                                  clien['boite_postale'],
                                ),
                                itemTable(
                                  "Téléphone fixe :",
                                  clien['phone_fix'],
                                ),
                                itemTable(
                                  "Téléphone mobile :",
                                  clien['phone_mobil'],
                                ),
                                itemTable(
                                  "Adresse E-mail :",
                                  clien['address_mail'],
                                ),
                                itemTable(
                                  "Crée le :",
                                  DateFormat(
                                    "dd/MM/yyyy HH:mm:s",
                                  ).format(DateTime.parse(clien['created_at'])),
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
                                    oCcy.format(clien['solde']),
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
                                future: mvtclients,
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
                                  await mvtclients,
                                  clien['denomination'] +
                                      DateFormat(
                                        '-yyyy-MM-dd-HH-mm-ss',
                                      ).format(DateTime.now()),
                                  context,
                                  'Rapport des mouvements de : ' +
                                      clien['denomination'],
                                ),
                            child: Text("Export Excel"),
                          ),
                          SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (builder) => MvtClientPDF(
                                        mvtclient: mvtclients,
                                        titre:
                                            'Rapport des mouvements de : ' +
                                            clien['denomination'],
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
