import 'dart:math';

import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/models/depot.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

import '../controllers/article_controller.dart';
import '../controllers/constant_controller.dart';
import '../models/article/article.dart';
import '../models/article/famille.dart';
import '../models/article/prix_article.dart';
import '../models/article/sous_famille.dart';

Future<String> lastIdTable(String table, String prefix) async {
  var ints = await lastId(table);
  return '$prefix${ints.toString().padLeft(6, '0')}';
}

Future<String> getDateNow() async {
  return '${DateTime.now().year}-${DateTime.now().month > 9 ? DateTime.now().month : '0${DateTime.now().month}'}-${DateTime.now().day > 9 ? DateTime.now().day : '0${DateTime.now().day}'}';
}

//num_doc
Future<String> documentNum(String prefix) async {
  var ints = await lastId('documents');
  return '$prefix${ints.toString().padLeft(8, '0')}';
}

//
Future<String> numeroDocumentTable(int type, String prefix) async {
  var ints = await lastDocunId(type);
  return '$prefix${ints.toString().padLeft(7, '0')}';
}

Future<int> lastDocunId(int type) async {
  /* final db = await DatabaseHelper.instance.database;
  var count = await db.rawQuery(
      ''' SELECT COUNT(*) AS counts FROM documents WHERE type_doc=$type ''');
  return int.parse(count[0]['counts'].toString()) + 1; */
   return 0;
}

Color violet = Color(0xFF262262);
TextStyle styleHome =
    TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold);

void uploadNextData(BuildContext context) async {
  FilePickerResult? pickedFile = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
    allowMultiple: false,
  );

  /// file might be picked
  if (pickedFile != null) {
    var path = pickedFile.files.first.path!;
    final input = File(path).readAsBytesSync();
    var excel = Excel.decodeBytes(input);
    for (var table in excel.tables.keys) {
      /*  print(table); //sheet Name */
      /* print(excel.tables[table]!.getRowHeights);
        print(excel.tables[table]!.maxRows); */
      for (var row in excel.tables[table]!.rows) {
        if (row[2] != null) {
          if (row[0]!.value.toString() != "Ref") {
            String sousFamilleId;
            if (row[1] == null) {
              var fam = await constantAll(table: "sous_familles");
              sousFamilleId = fam.first['id'];
            } else {
              var famille =
                  await familleByName("familles", row[1]!.value.toString());
              if (famille.isEmpty) {
                var famil = Famille(
                    id: const Uuid().v4(),
                    compagny_id: await getCompagnyId(),
                    code: 'FA',
                    name: row[1]!.value.toString(),
                    synchronise: 0);
                await familleInsert(famil, "familles");
                var sousFamil = SousFamille(
                    id: const Uuid().v4(),
                    code: 'SOUF',
                    name: row[1]!.value.toString(),
                    familleId: famil.id,
                    synchronise: 0);
                sousFamilleId = sousFamil.id!;
                await familleInsert(sousFamil, "sous_familles");
              } else {
                var sousFamilles =
                    await sousFamilleByFamille("sous_familles", famille['id']);
                if (sousFamilles.isEmpty) {
                  var sousFamil = SousFamille(
                      id: const Uuid().v4(),
                      code: 'SOUF',
                      name: row[1]!.value.toString(),
                      familleId: famille['id'],
                      synchronise: 0);
                  sousFamilleId = sousFamil.id!;
                  await familleInsert(sousFamil, "sous_familles");
                } else {
                  sousFamilleId = sousFamilles['id'];
                }
              }
            }

            var marq = await constantAll(
              table: "marques",
            );
            var unite = await constantAll(
              table: "unites",
            );

            var article = Article(
              id: const Uuid().v4(),
              code: row[0]!.value.toString(),
              code_bar: generateCodeBar(),
              name: row[2]!.value.toString(),
              sous_famille_id: sousFamilleId,
              marque_id: marq.first['id'],
              unite_id: unite.first['id'],
              is_stock: 1,
              image: "",
              compagny_id: await getCompagnyId(),
              alert_stock: 5,
              synchronise: 0,
            );
            var prixBouti = ArticleBoutique(
                id: Uuid().v4(),
                article_id: article.id,
                boutique_id: await getBoutiqueId(),
                price_buy: 0,
                price_seller: row[3] != null
                    ? double.tryParse(
                        row[3]!.value.toString().replaceAll(' ', ''))
                    : 0,
                synchronise: 0);
            await articleInsert(article);

            await constantInsert(prixBouti, 'article_boutiques');
            var dep = await familleByName("depots", row[5]!.value.toString());
            var depotId;
            if (dep.isEmpty) {
              var depot = Depot(
                  id: Uuid().v4(),
                  boutique_id: await getBoutiqueId(),
                  code: "F0001",
                  name: row[5]!.value.toString(),
                  defaut: 0,
                  synchronise: 0);
              await constantInsert(depot, 'depots');
              depotId = depot.id;
            } else {
              depotId = dep['id'];
            }

            if (row[4] != null) {
              storeStock(article.id!, double.parse(row[4]!.value.toString()),
                  prixBouti.price_buy!,prixBouti.price_seller!,
                  depotId: depotId);
            }
          }
        }
      }
      SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.remove("docInvId");

      Navigator.pushNamed(context, '/product');
    }
  }

  try {} catch (e) {
    Navigator.pushNamed(context, '/product');
    print(e.toString());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Erreur dans votre fichier excel, veuillez utiliser le model ${e.toString()}')));
  }
}

String generateCodeBar() {
  var code = "";
  for (var i = 0; i < 13; i++) {
    code += Random().nextInt(10).toString();
  }
  return code;
}

 Widget textField(TextEditingController controller, String name, int flex,
      {TextInputType type = TextInputType.name,
      bool required = true,
      bool isDisabled = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          style: const TextStyle(height: 1),
          controller: controller,
          keyboardType: type,
          readOnly: isDisabled,
          validator: (value) =>
              (value!.isEmpty && required) ? 'Ce champs est obligatore' : null,
          decoration: InputDecoration(
              hintText: '',
              label: Text(name),
              border: const OutlineInputBorder()),
        ),
      ),
    );
  }
void msgScalfold(BuildContext context,String msg){
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}