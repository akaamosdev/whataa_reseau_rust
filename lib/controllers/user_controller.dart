import 'dart:convert';

import 'package:whataa/api/helper_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/loading.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../api/api_url.dart';
import '../models/api_response.dart';
import '../models/user.dart';

Future<User> userInsert(User user) async {
  /* final db = await DatabaseHelper.instance.database;
  db.insert(
    "users",
    user.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return user;
}

// get token
Future<String> getToken() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString('token') ?? '';
}

// logout
Future<bool> logout() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  //return await pref.clear();
  pref.remove("uploadLogo");
  pref.remove("user");
  return await pref.remove('token');
}

//connfirme logout
Future<void> confirmeLogout(BuildContext context) async {
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Confirmation"),
        content: Text("Vous êtes sûr de vouloir vous deconnecter ?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, 'Non');
            },
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () async {
              logout().then(
                (value) => {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => Loading()),
                    (route) => false,
                  ),
                },
              );
              Navigator.pop(context, 'Oui');
            },
            child: const Text('Oui'),
          ),
        ],
      );
    },
  );
}

Future<String> getUserId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString('userId')!;
}

Future<User?> getUserById(int userId) async {
  // final db = await DatabaseHelper.instance.database;
  /*  final List<Map<String, dynamic>> maps = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [userId],
  ); */
  final maps = {};

  if (maps.isNotEmpty) {
    return User(
      id: maps[0]['id'],
      name: maps[0]['name'],
      phone: maps[0]['phone'],
      email: maps[0]['email'],
      password: maps[0]['password'],
      boutique_id: maps[0]['boutique_id'],
      depot_id: maps[0]['depot_id'],
      role_id: maps[0]['role_id'],
      statut: maps[0]['statut'],
      synchronise: maps[0]['synchronise'],
    );
  }
  return null;
}

//
Future<List<String>> userCurrent() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getStringList('user') ?? [];
}

//
Future<String> userCurrentId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getStringList('user')![0];
}

Future<bool> saleNegative() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  if ((pref.getInt('saleNegative') != null &&
      pref.getInt('saleNegative')! == 1)) {
    return true;
  } else {
    return false;
  }
}

//
Future<String> getKeyLicence() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString('keyLicence') ?? "";
}

Future<String> getCategoryLicence() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString('categoryLicence') ?? "";
}

Future<int> getNbSession() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getInt('sessionTests') ?? 0;
}

Future<void> setNbSession() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  if (!await checkNbSessionExist()) {
    await pref.setInt('sessionTests', 15);
  }
  await pref.setInt('sessionTests', await getNbSession() - 1);
}

//check is session exists
Future<bool> checkNbSessionExist() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.containsKey('sessionTests');
}

Future<bool> removeKeyLicence() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  pref.remove('keyLicence');
  return true;
}

//get user
Future<List<Map<String, dynamic>>> usersAll(String search) async {
  List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse(userGetURL),
      headers: await headerCustom(),
    );
    if (resp.statusCode == 200) {
      data =(jsonDecode(resp.body) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
  } catch (e) {
    print(e.toString());
  }
  return data;
}

Future<bool> checkDatabaseExist() async {
  try {
    final resp = await http.post(
      Uri.parse(checkDatabaseURL),
      headers: await headerCustom(),
    );
   // print(resp.body);
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body)['statut'] as bool;
    }
  } catch (e) {
    print(e.toString());
  }
  return false;
}

//get user
Future<Map<String, dynamic>> loginLocal(String name, String password) async {
  /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
      SELECT * FROM users 
      WHERE LOWER(users.name) = LOWER("$name") AND users.password="$password"
   ''');
  return datas.isNotEmpty ? datas[0] : {}; */
  return {};
}

//get user by email
Future<Map<String, dynamic>> verifyEmail(String email) async {
  /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
      SELECT * FROM users WHERE email='$email'
   ''');
  return datas.isNotEmpty ? datas[0] : {}; */
  return {};
}

//verify licence key
Future<ApiResponse> verifyKey(String licenceKey) async {
  ApiResponse apiResponse = ApiResponse();
  var gerants = await constantAll(table: 'users');
  var compagny = await constantAll(table: 'compagnies');
  var gerant = gerants.first;
  try {
    final response = await http.post(
      Uri.parse(verifyKeyURL),
      headers: {'Accept': 'application/json'},
      body: {
        "licence_key": licenceKey,
        "gerant": gerant['name'],
        "phone": gerant['phone'],
        "email": gerant['email'],
        "compagny": compagny.first['denomination'],
      },
    );
    // print(response.body);
    switch (response.statusCode) {
      case 200:
        var stt = jsonDecode(response.body)['statut'];
        if (stt) {
          var category = jsonDecode(response.body)['category'];
          SharedPreferences pref = await SharedPreferences.getInstance();
          await pref.setString("categoryLicence", category.toString());
          apiResponse.data = licenceKey;
        } else {
          apiResponse.error = response.body;
          apiResponse.data = null;
        }

        break;
      case 401:
        apiResponse.error = unauthorized;
        break;
      default:
        apiResponse.error = somethingWentWrong;
        break;
    }
  } catch (e) {
    apiResponse.error = serverError;
  }
  return apiResponse;
}

//remove key licence
Future<bool> removeKeyLicenceApi(String licenceKey) async {
  var stt = false;
  try {
    final response = await http.post(
      Uri.parse(removeKeyURL),
      headers: {'Accept': 'application/json'},
      body: {"licence_key": licenceKey},
    );
    switch (response.statusCode) {
      case 200:
        stt = jsonDecode(response.body)['statut'];
        break;
      default:
    }
  } catch (e) {
    print(e.toString());
  }
  return stt;
}

Future<ApiResponse> sendPasswordByEmail(Map<String, dynamic> user) async {
  ApiResponse apiResponse = ApiResponse();
  try {
    final response = await http.post(
      Uri.parse(sendPassword),
      headers: {'Accept': 'application/json'},
      body: {
        "email": user['email'],
        "name": user['name'],
        "phone": user['phone'],
        "password": user['password'],
      },
    );
    switch (response.statusCode) {
      case 200:
        apiResponse.data = 'success';

        break;
      case 401:
        apiResponse.error = unauthorized;
        break;
      default:
        apiResponse.error = somethingWentWrong;
        break;
    }
  } catch (e) {
    apiResponse.error = serverError;
  }
  return apiResponse;
}
