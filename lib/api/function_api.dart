import 'dart:convert';
import 'dart:io';

import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whataa/pref_store.dart';
import '../controllers/constant_controller.dart';
import '../models/api_response.dart';

Future<ApiResponse> sendDataApi(List datas, String table) async {
  ApiResponse returnApi = ApiResponse();

  try {
    final response = await http.post(
      Uri.parse(sendData),
      headers: {'Accept': 'application/json'},
      body: {
        'userID': await getUserId(),
        'table': table,
        'datas': jsonEncode(datas),
      },
    );
    switch (response.statusCode) {
      case 200:
        for (var data_update in datas) {
          await updateColumn(table, data_update['id']);
        }
        // updateColumns(table, datas as List<Map<String, dynamic>>);
        break;
    }
  } catch (e) {
    returnApi.error = e.toString();
  }

  return returnApi;
}

//login for web
Future<ApiResponse> loginApi(String email, String password) async {
  ApiResponse returnApi = ApiResponse();
try {
  final response = await http.post(
    Uri.parse(loginURL),
    headers: await headerCustom(),
    body: jsonEncode({'email': email, 'password': password}),
  );
  if (response.statusCode == 200) {
    await storeSessionToken(jsonDecode(response.body));
    returnApi.data = jsonDecode(response.body)['user'];
  } else {
    returnApi.error = "Error";
  }
  } catch (e) {
    returnApi.error = e.toString();
    print(e.toString());
  }
  return returnApi;
}

//search
Future<ApiResponse> actualiseData(String userId) async {
  ApiResponse returnApi = ApiResponse();
  SmartDialog.showLoading(msg: "Mise à jour des données encours...");
  try {
    final response = await http.post(
      Uri.parse(actualiseURL),
      headers: {'Accept': 'application/json'},
      body: {'user_id': userId, 'last_sync': await getlastSync()},
    );
    print(await getlastSync());
    print(response.body);
    switch (response.statusCode) {
      case 200:
        var tables = listTables();
        var tran = jsonDecode(response.body)['datas'];
        for (var table in tables) {
          if (table != "admins") {
            if (tran[table] != null) {
              for (var model in tran[table]) {
                await insertDataWeb(model, table);
              }
            }
          }
        }

        SharedPreferences pref = await SharedPreferences.getInstance();
        final currentTime = DateTime.now().toUtc().toIso8601String();
        pref.setString("last_sync", currentTime);
        break;
    }
  } catch (e) {
    returnApi.error = e.toString();
    print(e.toString());
  }
  SmartDialog.dismiss();
  return returnApi;
}

listTables() {
  return [
    'users',
    'fournisseurs',
    'clients',
    'documents',
    'ligne_documents',
    'reglements',
    'articles',
    'familles',
    'sous_familles',
    'marques',
    'unites',
    'mode_paiements',
    'caisses',
    'depenses',
    'type_depenses',
    'compagnies',
    'admins',
    'reglement_documents',
    'depots',
    'boutiques',
    'article_boutiques',
  ];
}

void synchroniseApi() async {
  List tables = listTables();
  ApiResponse result = ApiResponse();

  for (var table in tables) {
    var tab = await tableSynchronise(table);
    if (tab.isNotEmpty) {
      int seconds = tab.length;

      SmartDialog.showLoading(
        msg: "${tab.length} $table en cours de synchronisation...",
      );
      result = await sendDataApi(tab, table);

      if (result.error == null) {
        seconds = 0;
      } else {
        print(result.error);
      }
      SmartDialog.dismiss();
    }
  }
}

Future<bool> isUploadLogo() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  if (!pref.containsKey("uploadLogo")) {
    pref.setBool("uploadLogo", true);
    return false;
  }
  return true;
}

//synchronise
Future<void> uploadImageAPI() async {
  List<String> tables = ['compagnies', 'articles'];
  for (var tab in tables) {
    if (tab == "compagnies") {
      var tabg = await sendLogoApi();
      if (tabg.isNotEmpty) {
        sendImageIn(tabg[0]['logo'], tabg[0]['id'], tab, 'logo');
      }
    } else {
      var tabg = await sendImageArticleApi();
      for (var tabA in tabg) {
        sendImageIn(tabA['image'], tabA['id'], tab, 'image');
      }
    }
  }
}

//
Future<void> sendImageIn(
  String image,
  String id,
  String table,
  String column,
) async {
  Map<String, String> header = {'Content-Type': 'multipart/form-data'};
  final Uri uploadUrl = Uri.parse(imageURL);
  SmartDialog.showLoading(msg: "image synchronisation");
  File imageFile = File(image);
  // Open the image file
  var stream = http.ByteStream(imageFile.openRead());
  stream.cast();
  // Get the length of the image
  var length = await imageFile.length();
  // Create a multipart request
  var request = http.MultipartRequest('POST', uploadUrl);
  // Add the file to the request
  var multipartFile = http.MultipartFile(
    'image_local',
    stream,
    length,
    filename: imageFile.path.split('/').last,
  );
  // Add any additional data to the request if needed

  request.fields['id'] = id;
  request.fields['table'] = table;
  request.fields['column'] = column;
  request.headers.addAll(header);
  request.files.add(multipartFile);

  // Send the request
  var response = await http.Response.fromStream(await request.send());
  // Handle response
  if (response.statusCode == 200) {
    //updateColumn(table, id);
  } else {
    print('Failed to upload image. Error: ${response.body}');
  }
  SmartDialog.dismiss();
}

// Save the image to local storage
Future<String> saveImage(File image) async {
  try {
    // Get the directory to store images
    final directory = await getApplicationDocumentsDirectory();
    final imageName = path.basename(image.path); // Get the image file name
    final localImagePath = path.join(directory.path, imageName);

    // Copy the file to local storage
    await image.copy(localImagePath);

    // Save the image name to the local database
    return localImagePath;
  } catch (e) {
    //print('Error saving image locally: $e');
    return "";
  }
}

Future<void> imageFromWeb(String compagnyId, String logo) async {
  String url = '$domain/$logo';
  final http.Response resp = await http.get(Uri.parse(url));

  try {
    final directory = await getTemporaryDirectory(); // Or use another directory
    var filePath = '${directory.path}/logo.png';

    File file = File(filePath);
    await file.writeAsBytes(resp.bodyBytes);
    updateLogo(filePath, compagnyId);
  } catch (e) {
    print('Error saving image locally: $e');
  }
}

//check user connected
Future<bool> getIsConnected() async {
  bool statut = false;
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      statut = true;
    }
  } on SocketException catch (_) {
    statut = false;
  }
  return statut;
}
