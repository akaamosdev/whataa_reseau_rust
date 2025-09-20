import 'package:shared_preferences/shared_preferences.dart';
import 'package:whataa/auth/create.dart';
import 'package:whataa/auth/key_licence.dart';
import 'package:whataa/auth/login.dart';
import 'package:whataa/comptoir.dart';
import 'package:whataa/controllers/article_controller.dart';
import 'package:whataa/controllers/function_statistic.dart';
import 'package:whataa/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:whataa/home_user.dart';

import 'controllers/user_controller.dart';

class Loading extends StatefulWidget {
  const Loading({super.key});

  @override
  _LoadingState createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {

  void _loadUserInfo() async {
/* SharedPreferences pref = await SharedPreferences.getInstance();
  pref.clear(); */
    String keyLicence = await getKeyLicence();
    int nbsession = await getNbSession();
    if (keyLicence.isNotEmpty || nbsession > 0) {
      String token = await getToken();
      if (token == '') {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginScreen()),
            (route) => false);
      } else {
        var user = await userCurrent();
        
        if (user[2] == "1") {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => Dashboard()),
              (route) => false);
        } else {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => ComptoirPage()),
              (route) => false);
        }
      }
      if (nbsession > 0) {
        await setNbSession();
      }
    } else {
      if (!(await checkNbSessionExist())) {
        await setNbSession();
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => SignScreen()),
            (route) => false);
      } else {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => KeyLicencePage()),
            (route) => false);
      }
    }
  }

  @override
  void initState() {
    _loadUserInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        color: Colors.white,
        child: Center(
            child: CircularProgressIndicator(
          color: Theme.of(context).primaryColor,
        )),
      ),
    );
  }
}
