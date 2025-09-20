import 'package:whataa/auth/login.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/api_response.dart';
import 'package:flutter/material.dart';
import '../components/widget.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  bool loading = false, isNewCompagny = false;
  void loginUser() async {
    var user = await verifyEmail(email.text);
    if (user.isNotEmpty) {
      ApiResponse sendResp = await sendPasswordByEmail(user);
      if (sendResp.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                "Vous avez reçu un mail contenant vos coordonnées")));
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => LoginScreen()));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("error : ${sendResp.error}")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Votre ce mail est introuvable ")));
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
              width: MediaQuery.of(context).size.width / 3,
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
                    height: 18,
                  ),
                  const Text(
                    'Reinitialisez votre mot de passe',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Entrer votre mail',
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
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.red),
                            controller: email,
                            decoration: InputDecoration(
                              hintText: "Votre e-mail",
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
                              : akabtn('Envoyer', context, () {
                                  sendForm();
                                  // Navigator.pushNamed(context, '/dashboard');
                                }),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => const LoginScreen()));
                            },
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Se connecter'),
                                Icon(Icons.chevron_right),
                              ],
                            ),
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
