import 'package:flutter/material.dart';
import 'package:whataa/controllers/auth_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import '../components/widget.dart';
import 'rese_password.dart';
import 'create.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name = TextEditingController();
  final TextEditingController _passWord = TextEditingController();

  bool loading = false, isNewCompagny = false, showPassword = false;
  final AuthService _authService = AuthService();

  void sendForm() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final user = await _authService.loginUser(name.text, _passWord.text);
    print(user);

    if (user.isNotEmpty) {
      if (int.parse(user['role_id'].toString()) == 1) {
        Navigator.of(context).pushNamed("/dashboard");
      } else {
        Navigator.pushNamed(context, '/home_user');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nom d'utilisateur ou mot de passe incorrect")),
      );
      setState(() {
        name.clear();
        _passWord.clear();
      });
    }

    setState(() => loading = false);
  }

  @override
  void initState() {
    getDataDefault();
    super.initState();
  }

  Future<void> getDataDefault() async {
    var user = await checkDatabaseExist();
    setState(() {
      isNewCompagny = user;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 UI reste identique
    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/back02.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                width: MediaQuery.of(context).size.width / 3,
                height: MediaQuery.of(context).size.width / 2.8,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.deepPurple),
                  borderRadius: BorderRadius.circular(15),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Image.asset("assets/images/logo.png", height: 80),
                    const SizedBox(height: 15),
                    const Text('Bienvenue', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text('Veuillez entrer votre Email ou Mot de passe'),
                    const Divider(color: Colors.white),
                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: name,
                            onFieldSubmitted: (_) => sendForm(),
                            decoration: inpputDeco('Nom d\'utilisateur', Icons.person),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResetPasswordPage()));
                                },
                                child: const Text('Mot de passe oublié ?'),
                              ),
                            ],
                          ),
                          TextFormField(
                            controller: _passWord,
                            obscureText: !showPassword,
                            onFieldSubmitted: (_) => sendForm(),
                            decoration: InputDecoration(
                              hintText: "Mot de passe",
                              filled: true,
                              fillColor: Colors.purple.withOpacity(0.1),
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => showPassword = !showPassword),
                                icon: Icon(showPassword ? Icons.remove_red_eye : Icons.remove_red_eye_outlined, size: 15),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                            ),
                          ),
                          const Divider(),
                          loading
                              ? CircularProgressIndicator(color: Colors.purple)
                              : akabtn('Se connecter', context, sendForm),
                          isNewCompagny
                              ? TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignScreen()));
                                  },
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [Text('Créer un compte'), Icon(Icons.chevron_right)],
                                  ),
                                )
                              : const SizedBox(),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
