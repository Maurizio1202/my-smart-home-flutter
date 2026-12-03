import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_application_1/Tools/dashboard.dart';
import 'package:flutter_application_1/api/firebase_api.dart';
import 'package:flutter_application_1/database/database_helper.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:provider/provider.dart';
import 'Pages/automation_page.dart';
import 'Tools/device_provider.dart';
import 'Pages/energy_page.dart';
import 'Pages/homePage.dart';
import 'Pages/device_page.dart';
import 'Pages/security_page.dart';


final navigatorKey = GlobalKey<NavigatorState>();

void main() async {

  //firebase init
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseApi().initNotifications();

  final db = DatabaseHelper.instance;
  await db.database;
  //wait for db init before running app
  DatabaseHelper.instance.database.then((_) {
    runApp(
      ChangeNotifierProvider(
        create: (context) => DeviceProvider(),
        child: const SmartHomeApp(),
      ),
    );
  });

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Color.fromARGB(0, 20, 0, 0),
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);


}

class SmartHomeApp extends StatefulWidget {

  const SmartHomeApp({super.key});

  @override
  State<SmartHomeApp> createState() => SmartHomeAppState();

}

class SmartHomeAppState extends State<SmartHomeApp> {

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();
    _firebaseMessaging.requestPermission();
  }

  BoxDecoration getGradientDecoration() {
    //gradiente per lo sfondo degli screen dell'app
    return const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFF2563EB),  
          Color(0xFF3B82F6),  
          Color(0xFF60A5FA),
          Color(0xFF93C5FD), 
          Color(0xFFBFDBFE), 
          Color.fromARGB(255, 255, 255, 255),
          Color.fromARGB(255, 255, 255, 255),
          Color(0xFFBFDBFE), 
          Color(0xFF93C5FD), 
          Color(0xFF60A5FA),
          Color(0xFF3B82F6),  
          Color(0xFF2563EB),  
        ],
        stops: [0.09, 0.09, 0.165, 0.165, 0.28, 0.28, 0.72, 0.72, 0.835, 0.835, 0.91, 0.91],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      )
    );
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getGradientDecoration(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        //title: 'Smart Home Manager',
        theme: ThemeData(
          textSelectionTheme: const TextSelectionThemeData(
            //tema del cursore del testo e dello sfondo del testo selezionato
            selectionHandleColor: Color(0xFF60A5FA),
            selectionColor: Color(0xFF3B82F6), 
            cursorColor: Color(0xFF2563EB),
          ),
          scaffoldBackgroundColor: Colors.transparent, 
          appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(0, 0, 0, 0),
            toolbarHeight: 50,
          ),
          useMaterial3: true,
        ),
        home: const DashBoard(),
        navigatorKey: navigatorKey,
        routes: {
          'lib/Pages/security_page.dart': (context) => const SecurityPage(),
          'lib/Pages/energy_page.dart': (context) => const EnergyPage(),
          'lib/Pages/automation_page.dart': (context) => const AutomationPage(),
          'lib/Pages/device_page.dart': (context) => const DevicePage(),
          'lib/Pages/homePage.dart': (context) => const HomePage(),
        },
      ),
    );
  }
}



  
