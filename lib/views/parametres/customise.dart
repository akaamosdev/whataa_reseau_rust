import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whataa/dashboard.dart';

class CustomisePage extends StatefulWidget {
  const CustomisePage({super.key});

  @override
  State<CustomisePage> createState() => _CustomisePageState();
}

class _CustomisePageState extends State<CustomisePage> {
  int page = 0;
  int tvaIsTicket = 0;
  TextEditingController mssage= TextEditingController();

  void storeData()async{
    SharedPreferences pref= await SharedPreferences.getInstance();
    pref.setStringList("customiseTicket", [
      tvaIsTicket.toString(),
      mssage.text
    ]);
    Navigator.of(context).push(MaterialPageRoute(builder: (builder)=>Dashboard()));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width / 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RadioListTile<int>(
                  groupValue: tvaIsTicket,
                  value: 0,
                  title: Text("Ne pas Afficher la TVA"),
                  onChanged: (int? value) {
                    setState(() {
                      tvaIsTicket = value!;
                    });
                  },
                ),
                RadioListTile<int>(
                  groupValue: tvaIsTicket,
                  value: 1,
                  title: Text("Afficher la TVA"),
                  onChanged: (int? value) {
                    setState(() {
                      tvaIsTicket = value!;
                    });
                  },
                ),
                TextField(
                  minLines: 3,
                  maxLines: 4,
                  controller: mssage,
                  decoration: InputDecoration(
                    filled: true,
                    labelText: "Message de remerciement",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 5,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      label: Text("Fermer"),
                    ),
                    SizedBox(width: 5,),
                    ElevatedButton.icon(
                      style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.greenAccent)),
                      onPressed: () {
                        storeData();

                      },
                      label: Text("Valider"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
