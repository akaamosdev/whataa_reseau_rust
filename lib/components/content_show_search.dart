import 'package:whataa/controllers/article_controller.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchAlertContent extends StatefulWidget {
  const SearchAlertContent({super.key});

  @override
  State<SearchAlertContent> createState() => _SearchAlertContentState();
}

class _SearchAlertContentState extends State<SearchAlertContent> {
  List<Map<String, dynamic>> _articles = [];
  Map<String, dynamic>? articleCu;
  void loadData() async {
    var art = await articleAll(" ", "");
    setState(() {
      _articles.addAll(art);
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
      backgroundColor: Colors.white,
      body: Container(
        child: Column(children: [
          TextFormField(
            onChanged: (value) async {
              var art = await articleAll(value, "");
              setState(() {
                _articles = art;
              });
            },
            decoration: const InputDecoration(
              label: Text('Rechercher......'),
              border: OutlineInputBorder(),
            ),
          ),
          Divider(),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  flex: 1,
                  child: Text(
                    'Code',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    'Code barre',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Expanded(
                  flex: 2,
                  child: Text(
                    'Article',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Expanded(
                flex: 1,
                child: Text(
                  'Prix achat',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                  flex: 1,
                  child: Text(
                    'Prix vente',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    'Stock',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(
              _articles.length,
              (index) => MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onDoubleTap: () async {
                    SharedPreferences pref =
                        await SharedPreferences.getInstance();
                    var item = _articles[index];
                    await pref.setStringList("articleFound", [
                      item['code'],
                      item['code_bar'],
                      item['name'],
                      item['price_buy'],
                      item['price_seller']
                    ]);
                    Navigator.of(context).pop(articleCu);
                  },
                  onTap: () {},
                  child: Container(
                    decoration: BoxDecoration(
                        //color: Colors.pinkAccent,
                        border: Border.all(color: Colors.black12)),
                    padding: EdgeInsets.all(5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            flex: 1,
                            child: Text('${_articles[index]['code'] ?? ""}')),
                        Expanded(
                            flex: 1,
                            child:
                                Text('${_articles[index]['code_bar'] ?? ""}')),
                        Expanded(
                            flex: 2,
                            child: Text('${_articles[index]['name'] ?? ""}')),
                        Expanded(
                          flex: 1,
                          child: Text('${_articles[index]['price_buy'] ?? ""}'),
                        ),
                        Expanded(
                            flex: 1,
                            child: Text(
                                '${_articles[index]['price_seller'] ?? ""}')),
                        Expanded(
                            flex: 1,
                            child: Text('${_articles[index]['stock'] ?? ""}')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        ]),
      ),
    );
  }
}
