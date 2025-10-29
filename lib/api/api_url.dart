// ----- STRINGS ------

//const url_local = "http://192.168.1.64:8000";
import 'package:whataa/controllers/user_controller.dart';

const urlApi = "http://127.0.0.1:3000";
//const domain_serve = "http://panel.whataa.net";
const domain = urlApi;
const baseURL = '$domain';
const loginURL = "$domain/auth/login";
const sendData = '$baseURL/senddata';
const loginWebURL = '$baseURL/getdata/local';
const getData = '$baseURL/getdata';
const imageURL = '$baseURL/sync/image';
const verifyKeyURL = '$baseURL/verify/key-licence';
const sendPassword = '$baseURL/send/password';
const actualiseURL = '$baseURL/actualise/locale';
const removeKeyURL = '$baseURL/remove/key-licence';
// ----- Errors -----
const serverError = 'Server error';
const unauthorized = 'Unauthorized';
const somethingWentWrong = 'Something went wrong, try again!';

// ------type de 
const checkDatabaseURL = "$baseURL/check_database";
const createCompagnyURL = "$baseURL/store_compagny";
const getDataTierURL = "$baseURL/all_tiers";
const lastCountURL = "$baseURL/last_count";
const paramGetURL = "$baseURL/params/";
const modePaieGetURL = "$baseURL/mode_paiement";
const sousFamilleByFamille = "$baseURL/sous_famille/by/";
const articleByIdURL= "$baseURL/article/";
const uploadURL= "$baseURL/upload";
const importArticleURL= "$baseURL/import_articles";
const soldeInitialURL= "$baseURL/solde_initial";
const docByIdURL= "$baseURL/vente/";
// Route usee
const userGetURL= "$baseURL/users";
const familleURL = "$baseURL/familles";
const sousfamilleURL = "$baseURL/sous_familles";
const articleURL = "$baseURL/articles";
const fournisseurURL = "$baseURL/fournisseurs";
const clientURL = "$baseURL/clients";
const venteURL= "$baseURL/ventes";
