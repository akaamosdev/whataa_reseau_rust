import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'components/constant_function.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final oCcy = NumberFormat("#,###.##", "fr");
  List<double> dataStatis = [];
  double? venteJour = 0,
      margeJour = 0,
      expentMonth = 0,
      stock = 0,
      detteFournisseur = 0,
      creance = 0,
      achatMonths=0,venteMonths=0,
      solde = 0;
  int nbArticle = 0, nbClient = 0, nbFournisseur = 0;
  late double margeDocToday = 0, saleToDay = 0;
  late double caAchat = 0,
      caVente = 0,
      marge = 0,
      margeMonth = 0,
      depenseMonth = 0;
  int nbsession = 0;
  getDataStatic() async {
    for (var i = 1; i <= 12; i++) {
      var graphes = await statistcGraphes(i);
      var stst = graphes.fold(
          0.0,
          (previousValue, element) =>
              previousValue + element['total_montant_net']);
      dataStatis.add(stst);
    }
  }

  void getDatas() async {
    var margeMonths = await getStatisticMonth();
    var article = await countTable("articles");
    var allMarge = await margeDocument();
    getDataStatic();
    saleToDay = allMarge.fold(
        0.0, (previousValue, element) => previousValue + element['sale']);
    margeDocToday = allMarge.fold(
        0.0, (previousValue, element) => previousValue + element["profit"]);
    var client = await countTable("clients");
    var expense = await expenseMonth();
    var achatMonth = await buysMonth();
    var stocksGloba = await stocksGlobal();
    var dette = await detteFournisseurs();
    var crean = await creanceClients();
    var sold = await soldeCaisse2(); //soldeCaisse();
    var ca = await caStocks();
    var nbse = await getNbSession();
    var vente=await salesMonth();

    setState(() {
     /*  margeMonth = margeMonths[0].fold(
          0.0,
          (previousValue, element) =>
              previousValue + (element['marge_brut'] ?? 0));
      depenseMonth = margeMonths[1].fold(
          0.0,
          (previousValue, element) =>
              previousValue + (element['mtn_dps'] ?? 0)); */
      nbArticle =0;// article['countT'];
      nbClient =0;// client['countT'];
      /* expentMonth = expense['depense'] != null
          ? double.parse(expense['depense'].toString())
          : 0;
      stock = stocksGloba["stock"] != null
          ? double.parse(stocksGloba["stock"].toString())
          : 0; */
      detteFournisseur = dette;
      creance = crean;
      solde = sold;
      caAchat = ca[0];
      caVente = ca[1];
      marge = ca[2];
      nbsession = nbse;
     // achatMonths=double.parse(achatMonth['achat'].toString());
    //  venteMonths=double.parse(vente['vente'].toString());
      //ad
      margeMonth=0.0;depenseMonth=0;
    });
  }

  @override
  void initState() {
    getDatas();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.width / 10,
            child: GridView.count(
              crossAxisCount: 5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2,
              children: [
                _itemContainer(
                    oCcy.format(saleToDay), 'Vente du jour', () {}),
                _itemContainer(
                    oCcy.format(margeDocToday), 'Marge du jour', () {}),
                _itemContainer(oCcy.format(venteMonths), 'Vente du mois', () {}),
                _itemContainer(
                    oCcy.format(achatMonths), 'Achat du mois', () {}),
                _itemContainer(
                    oCcy.format(expentMonth), 'Depense du mois', () {}),
              ],
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 1.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    child: SfCartesianChart(
                        isTransposed: false,
                        title: const ChartTitle(
                            text: "Mes ventes",
                            textStyle: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold)),
                        // Initialize category axis
                        primaryXAxis: const CategoryAxis(),
                        series: <ColumnSeries<SalesData, String>>[
                          ColumnSeries<SalesData, String>(
                            // Bind data source
                            dataSource: List.generate(
                                dataStatis.length,
                                (index) => SalesData(getNameMonth(index + 1),
                                    dataStatis[index])),
                            xValueMapper: (SalesData sales, _) => sales.year,
                            yValueMapper: (SalesData sales, _) => sales.sales,
                            dataLabelSettings: const DataLabelSettings(
                                isVisible: true, color: Colors.red),
                          )
                        ]),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2,
                    children: [
                      itemStatistique(
                          oCcy.format(stock), 'Stocks', () {}, Colors.red),
                      itemStatistique(oCcy.format(detteFournisseur),
                          'Dettes fournisseurs', () {}, Colors.green),
                      itemStatistique(oCcy.format(creance),
                          'Créances clients', () {}, Colors.black45),
                      itemStatistique(
                          '$nbArticle', 'Nb articles', () {}, Colors.black54),
                      itemStatistique('${oCcy.format(solde!.abs())}', 'Solde ${solde!>0?'Créditeur':'Débiteur'}',
                          () {}, Colors.black),
                      itemStatistique(oCcy.format(caAchat), 'C.A Achat', () {},
                          Colors.blue),
                      itemStatistique(oCcy.format(caVente), 'C.A Vente', () {},
                          Colors.orangeAccent),
                      itemStatistique(
                          oCcy.format(marge), 'C.A Marge', () {}, Colors.green),
                      itemStatistique(oCcy.format(margeMonth), 'Marge du mois',
                          () {}, Colors.green),
                      itemStatistique(oCcy.format(depenseMonth),
                          'Dépense de l\'année', () {}, Colors.blue),
                    ],
                  ),
                )
              ],
            ),
          ),
          //
          Container(
            margin: const EdgeInsets.only(top: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                nbsession > 0
                    ? Text(
                        "Nombre de session restant: ${nbsession.toString()} ",
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                            fontWeight: FontWeight.bold),
                      )
                    : const SizedBox(),
                Text(
                  'WhatsApp : +225 05 5595 4533 / 07 8760 2132',
                  style: styleHome,
                ),
                Text('Email : hello@3af-technology.com / amosaka55@gmail.com',
                    style: styleHome),
                Text('Site web : www.3af-technology.com', style: styleHome),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _itemContainer(
    String nbPaye,
    String title,
    Function onTap,
  ) {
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
                const Icon(
                  Icons.bar_chart,
                  size: 50,
                ),
                Text(
                  nbPaye,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget itemStatistique(
      String nbPaye, String title, Function onTap, Color bgcolor) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(7),
        color: bgcolor,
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
                Text(
                  nbPaye,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//
class SalesData {
  SalesData(this.year, this.sales);
  final String year;
  final double sales;
}
