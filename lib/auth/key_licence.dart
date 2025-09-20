import 'package:whataa/auth/create.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/api_response.dart';
import 'package:easy_mask/easy_mask.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../components/widget.dart';
import 'login.dart';

class KeyLicencePage extends StatefulWidget {
  const KeyLicencePage({super.key});

  @override
  State<KeyLicencePage> createState() => _KeyLicencePageState();
}

class _KeyLicencePageState extends State<KeyLicencePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController keyLicence = TextEditingController();
  bool loading = false, isNewCompagny = false;
  void loginUser() async {
    ApiResponse very = await verifyKey(keyLicence.text);
    if (very.data != null) {
      SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setString("keyLicence", very.data.toString());

      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Votre clé d'activation n'est pas valide ")));
    }
    setState(() {
      loading = false;
    });
  }

  sendForm() async {
    if (formKey.currentState!.validate()) {
      loginUser();
      setState(() {
        loading = true;
      });
    }
  }

  getDataDefault() async {
    var user = await checkDatabaseExist();
    if (user) {
      setState(() {
        isNewCompagny = true;
      });
    }
  }

  Future<void> _launchUrl() async {
    final whatsappUrl = Uri.parse("https://wa.me/+2250787602132");
    if (!await launchUrl(whatsappUrl)) {
      throw Exception('Could not launch $whatsappUrl');
    }
  }

  @override
  void initState() {
    // name.text = 'gerant@dp-treichville.com';
    // _passWord.text = 'gerant2023';
    getDataDefault();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage("assets/images/back02.jpg"), fit: BoxFit.cover),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              width: MediaQuery.of(context).size.width / 3.5,
              height: MediaQuery.of(context).size.width / 3.2,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.deepPurple,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    alignment: Alignment.topCenter,
                    child: Image.asset(
                      "assets/images/logo.png",
                      fit: BoxFit.cover,
                      height: 80,
                    ),
                  ),
                  const SizedBox(
                    height: 22,
                  ),
                  /* const Text(
                    'Bienvenue',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ), */
                  const Text(
                    'Veuillez entrer votre clé d\'activation',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  const Divider(
                    color: Colors.white,
                  ),
                  Form(
                      key: formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            onFieldSubmitted: (newValue) {
                              sendForm();
                            },
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.red),
                            inputFormatters: [
                              TextInputMask(
                                  mask: '9999-9999-9999-9999', reverse: false)
                            ],
                            controller: keyLicence,
                            decoration: InputDecoration(
                              hintText: "Votre clé d'activation",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none),
                              fillColor: Colors.purple.withOpacity(0.1),
                              filled: true,
                              prefixIcon: const Icon(Icons.lock),
                            ),
                          ),
                          const Divider(),
                          loading
                              ? CircularProgressIndicator(
                                  color: violet.withOpacity(0.1),
                                )
                              : akabtn('Valider', context, () {
                                  sendForm();
                                }),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextButton.icon(
                                onPressed: _launchUrl,
                                icon: Icon(Icons.chat),
                                label:
                                    Text('+225 07 8760 2132 / 05 5595 4533')),
                          )
                        ],
                      ))
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }
}
