import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/fournisseur_controller.dart';
import 'package:whataa/models/fournisseur.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/client_controller.dart';
import '../../controllers/constant_controller.dart';
import '../../controllers/user_controller.dart';
import '../../models/reglement.dart';

class FournisseurCreatePage extends StatefulWidget {
  Map<String,dynamic> fournisseur;
  FournisseurCreatePage({super.key, required this.fournisseur});

  @override
  State<FournisseurCreatePage> createState() => _FournisseurCreatePageState();
}

class _FournisseurCreatePageState extends State<FournisseurCreatePage> {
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

  //

  void storeForm() async {
    var four = Fournisseur(
        id: widget.fournisseur.isNotEmpty
            ? widget.fournisseur['id']
            : const Uuid().v4(),
        code: code.text,
        denomination: denomination.text,
        nb_commerce: nb_commerce.text,
        nb_contribuable: nb_contribuable.text,
        address_phy: address_phy.text,
        boite_postale: boite_postale.text,
        phone_fix: phone_fix.text,
        phone_mobil: phone_mobil.text,
        faxe: faxe.text,
        boutique_id: await getBoutiqueId(),
        address_mail: address_mail.text,
        synchronise: 0);
    if (widget.fournisseur.isNotEmpty) {
      await fournisseurUpdate(four);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fournisseur modifié avec succès')));
      Navigator.pushNamed(context, '/fournisseur');
    } else {
      await fournisseurInsert(four);
     /*  if (solde.text != "0") {
        var reg = Reglement(
            id: const Uuid().v4(),
            user_id: await userCurrentId(),
            document_id: "",
            caisse_id: await caisseDefault(),
            reglement_num: await lastIdReglement('MVT', fournisseurId: "!="),
            reglement_date: DateFormat("yyyy-MM-dd").format(DateTime.now()),
            montant: -1 * double.parse(solde.text),
            fournisseur_id: four.id,
            boutique_id: await getBoutiqueId(),
            client_id: '',
            mode_paiement_id: await modePaimentDefault(),
            commentaire: 'Solde initial',
            reference: '',
            synchronise: 0);
        await reglementInsert(reg);
      } */
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fournisseur enregistré avec succès')));
      Navigator.pushNamed(context, '/fournisseur');
    }
  }

  void _loadData() async {
    if (widget.fournisseur.isNotEmpty) {
      editForm();
    } else {
      var cod = await lastIdTable('fournisseurs', 'FRS');
      setState(() {
        isSolde = false;
        code.text = cod;
      });
    }
  }

  void editForm() async {
    var four = widget.fournisseur;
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
              opacity: 1),
        ),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.height,
            height: MediaQuery.of(context).size.width / 2.2,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(10)),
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
                            icon: const Icon(Icons.arrow_back)),
                        const Text('Formulaire')
                      ],
                    ),
                    Row(
                      children: [
                        textField(code, 'Code', 1),
                        textField(denomination, 'Denomination', 2)
                      ],
                    ),
                    Row(
                      children: [
                        textField(nb_commerce, 'N° RC ', 1, required: false),
                        textField(nb_contribuable, 'N° CC ', 1, required: false)
                      ],
                    ),
                    Row(
                      children: [
                        textField(address_phy, 'Adresse géographie ', 1,
                            required: false),
                      ],
                    ),
                    Row(
                      children: [
                        textField(boite_postale, 'Boite postale ', 1,
                            required: false),
                        textField(phone_fix, 'N° Tél Fixe', 1, required: false)
                      ],
                    ),
                    Row(
                      children: [
                        textField(phone_mobil, 'N° Tél. Mobile', 1,
                            required: true),
                        textField(address_mail, 'E.Mail', 1, required: false)
                      ],
                    ),
                    Row(
                      children: [
                        textField(faxe, 'N° Faxe ', 1, required: false),
                        textField(solde, 'Solde', 1,
                            required: false, isDisabled: isSolde)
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
                              Navigator.of(context).pushNamed('/fournisseur');
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Fermer'),
                          ),
                          ElevatedButton.icon(
                            style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.all(Colors.green)),
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                storeForm();
                              }
                            },
                            icon: const Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Valider',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                )),
          ),
        ),
      ),
    );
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
}
