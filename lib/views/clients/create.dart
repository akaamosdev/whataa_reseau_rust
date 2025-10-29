import 'package:intl/intl.dart';
import 'package:whataa/api/api_url.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/client.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:whataa/models/document.dart';

class ClientCreatePage extends StatefulWidget {
  final Map<String,dynamic> client;
  const ClientCreatePage({super.key, required this.client});

  @override
  State<ClientCreatePage> createState() => _ClientCreatePageState();
}

class _ClientCreatePageState extends State<ClientCreatePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController code = TextEditingController();
  TextEditingController denomination = TextEditingController();
  TextEditingController nb_commerce = TextEditingController();
  TextEditingController nb_contribuable = TextEditingController();
  TextEditingController address_phy = TextEditingController();
  TextEditingController boite_postale = TextEditingController();
  TextEditingController phone_fix = TextEditingController();
  TextEditingController phone_mobil = TextEditingController();
  TextEditingController faxe = TextEditingController();
  TextEditingController address_mail = TextEditingController();
  TextEditingController solde = TextEditingController(text: "0");
  bool isSolde = true;

  String table = "clients";

  //

  void storeForm() async {
    var client = Client(
      id: widget.client.isNotEmpty ? widget.client['id'] : const Uuid().v4(),
      code: code.text,
      denomination: denomination.text,
      nb_commerce: nb_commerce.text,
      nb_contribuable: nb_contribuable.text,
      address_phy: address_phy.text,
      boite_postale: boite_postale.text,
      phone_fix: phone_fix.text,
      phone_mobil_1: phone_mobil.text,
      faxe: faxe.text,
      defaut: 0,
      boutique_id: await getBoutiqueId(),
      address_mail: address_mail.text,
      solde_initial: double.tryParse(solde.text),
      synchronise: 0,
    );
    ApiResponse respApi = ApiResponse();
    if (widget.client.isNotEmpty) {
      respApi = await updateDataApi(client, clientURL);
    } else {
      respApi = await insertDataApi(client, clientURL);
      if (double.parse(solde.text) != 0) {
        var doc = Document(
            id: const Uuid().v4(),
            user_id: await getUserId(),
            document_num: 'SIC00000',
            type_doc: 2,
            nombre_article: 1,
            montant_net: double.parse(solde.text),
            montant_ttc: double.parse(solde.text),
            montant_remise: 0,
            montant_airsi: 0,
            montant_tva: 0,
            fournisseur_id: "",
            client_id: client.id!,
            document_date: DateFormat('yyyy-mm-dd').format(DateTime.now()),
            depot_id: await getdepotDefautId(),
            boutique_id: await getBoutiqueId(),
            commentaire: "",
            synchronise: 0);
        await soldeInitial(doc);
      }
    }
    if (respApi.data != null) {
      msgScalfold(context, respApi.data.toString());
      Navigator.pushNamed(context, '/client');
    } else {
      msgScalfold(context, respApi.error.toString());
    }
  }

  void _loadData() async {
    if (widget.client.isNotEmpty) {
      editForm();
    } else {
      var cod = await lastIdTable('clients', 'CLS');
      setState(() {
        isSolde = false;
        code.text = cod;
      });
    }
  }

  void editForm() async {
    var four = widget.client;
    setState(() {
      code.text = four['code'] ?? "";
      denomination.text = four['denomination'] ?? "";
      nb_commerce.text = four['nb_commerce'] ?? "";
      nb_contribuable.text = four['nb_contribuable'] ?? "";
      address_phy.text = four['address_phy'] ?? "";
      boite_postale.text = four['boite_postale'] ?? "";
      phone_fix.text = four['phone_fix'] ?? "";
      phone_mobil.text = four['phone_mobil'] ?? "";
      faxe.text = four['faxe'] ?? "";
      address_mail.text = four['address_mail'] ?? "";
      solde.text = four['solde'].toString();
    });
  }

  @override
  void initState() {
    _loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg-naturel-03.jpg"),
            fit: BoxFit.cover,
            opacity: 1,
          ),
        ),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width / 2,
            height: MediaQuery.of(context).size.width / 2.2,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const Text('Formulaire client'),
                    ],
                  ),
                  Row(
                    children: [
                      textField(code, 'Code', 1),
                      textField(denomination, 'Denomination', 2),
                    ],
                  ),
                  Row(
                    children: [
                      textField(nb_commerce, 'N° RC ', 1, required: false),
                      textField(nb_contribuable, 'N° CC ', 1, required: false),
                    ],
                  ),
                  Row(
                    children: [
                      textField(
                        address_phy,
                        'Adresse géographie ',
                        1,
                        required: false,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      textField(
                        boite_postale,
                        'Boite postale ',
                        1,
                        required: false,
                      ),
                      textField(phone_fix, 'N° Tél Fixe', 1, required: false),
                    ],
                  ),
                  Row(
                    children: [
                      textField(
                        phone_mobil,
                        'N° Tél. Mobile',
                        1,
                        required: true,
                      ),
                      textField(address_mail, 'E.Mail', 1, required: false),
                    ],
                  ),
                  Row(
                    children: [
                      textField(faxe, 'N° Faxe ', 1, required: false),
                      textField(
                        solde,
                        'Solde',
                        1,
                        required: false,
                        isDisabled: isSolde,
                      ),
                    ],
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/client');
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Fermer'),
                        ),
                        ElevatedButton.icon(
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.green,
                            ),
                          ),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              storeForm();
                            }
                          },
                          icon: const Icon(Icons.check, color: Colors.white),
                          label: const Text(
                            'Valider',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
