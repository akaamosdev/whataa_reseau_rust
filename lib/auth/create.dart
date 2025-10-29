import 'dart:io';

import 'package:whataa/api/helper_function.dart';
import 'package:whataa/controllers/compagny_controller.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/dashboard.dart';
import 'package:whataa/message_constant.dart';
import 'package:whataa/models/api_response.dart';
import 'package:flutter/material.dart';

import '../components/widget.dart';

class SignScreen extends StatefulWidget {
  const SignScreen({super.key});

  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController compagny = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _passWord = TextEditingController();
  bool loading = false;
  bool edit = false;
  bool showPWD = false;
  String imageProd = "";

 /*  void userStore() async {
    try {
      var comp = Compagny(
          id: Uuid().v4(),
          denomination: compagny.text,
          cigle: compagny.text.substring(0, 2),
          date_created:
              DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
          capital_so: "FCFA",
          statut_juridique_id: 1,
          nb_contribuable: "",
          nb_commerce: "",
          secteur_act: "",
          responsable: "",
          address_phy: '',
          phone_fix: phone.text,
          phone_mobil: phone.text,
          taux_tva: 0,
          taux_airsi: 0,
          address_mail: "",
          sale_negative: 0,
          logo: await saveImage(File(imageProd)),
          synchronise: 0);
      await constantInsert(comp, 'compagnies');
      var admin = Admin(
          id: Uuid().v4(),
          name: name.text,
          email: _email.text,
          password: _passWord.text,
          phone: phone.text,
          compagny_id: comp.id!,
          synchronise: 0);
      await constantInsert(admin, 'admins');
      //
      var boutiq = Boutique(
          id: Uuid().v4(),
          compagny_id: comp.id,
          code: "B001",
          name: comp.denomination,
          synchronise: 0);
      await constantInsert(boutiq, 'boutiques');
      var user = User(
          id: Uuid().v4(),
          name: name.text,
          phone: phone.text,
          password: _passWord.text,
          role_id: 1,
          email: _email.text,
          boutique_id: boutiq.id!,
          depot_id: "",
          statut: 1,
          synchronise: 0);

      var stat = await constantInsert(user, "users");
      await storeDataDefault(comp, boutiq);
      SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setStringList("user", [
        user.id.toString(),
        user.name,
        user.email,
        user.password,
        user.phone,
        user.boutique_id.toString(),
        user.role_id.toString(),
        "",
      ]);
      await pref.setString('userId', user.id);
      await pref.setString('token', const Uuid().v4());
      await pref.setString("devise", comp.capital_so!);

      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Dashboard()),
          (route) => true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("error : $e")));
      /* Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Dashboard()),
          (route) => true); */
    }
  }
 */
  
  void createComp()async{
   try {
      ApiResponse resp= ApiResponse();
    Map<String,dynamic> datas={
      "name":compagny.text,
      "username":name.text,
      "phone":phone.text,
      "email":_email.text,
      "password":_passWord.text,
      "imageProd":imageProd
    };
    resp = await createCompagny(datas);
    if (resp.error==null) {
      msgScafold(context, resp.data.toString());
    Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Dashboard()),
          (route) => true);
    } else {
      
      msgScafold(context, resp.error.toString());      
    }
   } catch (e) {
     print(e.toString());
     setState(() {
       loading=false;
     });
   }
  }
  
  @override
  void initState() {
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
          child: Container(
            padding: const EdgeInsets.all(20),
            width: MediaQuery.of(context).size.width / 3,
            height: MediaQuery.of(context).size.width / 2,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: Colors.deepPurple,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  /* Container(
                    alignment: Alignment.topCenter,
                    child: Image.asset(
                      "assets/images/logo.png",
                      fit: BoxFit.cover,
                      height: 80,
                    ),
                  ), */
                  const Text(
                    'Créer un compte',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text('Veuillez créer votre compte pour commencer'),
                  const Divider(
                    color: Colors.white,
                  ),
                  Form(
                      key: formKey,
                      child: Column(
                        children: [
                          imageProd != ""
                              ? Container(
                                  height: 80,
                                  padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          width: 1, color: Colors.black12),
                                      color: Colors.grey.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(0)),
                                  child: Image.file(
                                    File(imageProd),
                                    fit: BoxFit.cover,
                                    height: 60,
                                  ))
                              : Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 0),
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      String imgpath = await uploadImage();
                                      setState(() {
                                        imageProd = imgpath;
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.image,
                                    ),
                                    label: Text('Choisir votre logo'),
                                  ),
                                ),
                          const Divider(
                            color: Colors.white,
                          ),
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TextFormField(
                              validator: (value) => value!.isEmpty
                                  ? 'Nom entreprise obligatoire'
                                  : null,
                              controller: compagny,
                              decoration: inpputDeco(
                                'Entreprise',
                                Icons.person,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TextFormField(
                              validator: (value) => value!.isEmpty
                                  ? 'Nom utilisateur obligatoire'
                                  : null,
                              controller: name,
                              decoration: inpputDeco(
                                'Nom dutlisateur',
                                Icons.person,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TextFormField(
                              validator: (value) => value!.isEmpty
                                  ? 'Téléphone obligatoire'
                                  : null,
                              controller: phone,
                              decoration: inpputDeco(
                                'Téléphone mobile',
                                Icons.phone,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TextFormField(
                              validator: (value) =>
                                  value!.isEmpty ? 'Email obligatoire' : null,
                              controller: _email,
                              decoration: inpputDeco(
                                'Email',
                                Icons.mail,
                              ),
                            ),
                          ),
                          Container(
                            child: TextFormField(
                              validator: (value) => value!.isEmpty
                                  ? 'Mot de passe obligatoire'
                                  : null,
                              obscureText: !showPWD,
                              controller: _passWord,
                              decoration: InputDecoration(
                                  hintText: "Mot de passe",
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none),
                                  fillColor: Colors.purple.withOpacity(0.1),
                                  filled: true,
                                  prefixIcon: const Icon(Icons.lock),
                                  suffixIcon: MouseRegion(
                                    child: IconButton(
                                        onPressed: () {
                                          setState(() {
                                            showPWD = !showPWD;
                                          });
                                        },
                                        icon: Icon(
                                          showPWD
                                              ? Icons.remove_red_eye_outlined
                                              : Icons.remove_red_eye,
                                          size: 15,
                                        )),
                                  )),
                            ),
                          ),
                          const Divider(),
                          loading
                              ? CircularProgressIndicator(
                                  color: Colors.purple.withOpacity(0.1),
                                )
                              : akabtn('Se connecter', context, () {
                                  if (formKey.currentState!.validate()) {
                                    if (imageProd.isNotEmpty) {
                                      createComp();
                                      setState(() {
                                        loading = true;
                                      });
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                              content: Text(
                                                  "Veuillez choisir un logo svp")));
                                    }
                                  }
                                  // Navigator.pushNamed(context, '/dashboard');
                                }),
                          /* Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Vous déjà un compte ? '),
                              TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pushNamed("/login");
                                  },
                                  child: const Text("Connectez-vous")),
                            ],
                          ), */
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
