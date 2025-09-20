import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_localization/flutter_localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //
  await windowManager.ensureInitialized();
  WindowOptions windowOptions = const WindowOptions(
    //1300
    size: Size(1300, 800),
    minimumSize: Size(1300, 800),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
    windowButtonVisibility: false,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  await FlutterLocalization.instance.ensureInitialized();
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
   final FlutterLocalization _localization = FlutterLocalization.instance;


   @override
   void initState() {
     super.initState();
     _localization.init(mapLocales: [
      MapLocale('fr',{
        'countryCode':'+225',
        'scriptCode':'53'
      })
     ], initLanguageCode: 'fr');
      _localization.onTranslatedLanguage = _onTranslatedLanguage;
   }
    void _onTranslatedLanguage(Locale? locale) {
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      supportedLocales: _localization.supportedLocales,
      localizationsDelegates: _localization.localizationsDelegates,
      debugShowCheckedModeBanner: false,
      initialRoute: '/loading',
      routes: routes,
      theme: ThemeData(
          textTheme: const TextTheme(
              labelMedium: TextStyle(fontFamily: 'Lato', fontSize: 16))),
      // here
      navigatorObservers: [FlutterSmartDialog.observer],
      // here
      builder: FlutterSmartDialog.init(),
    );
  }
}
