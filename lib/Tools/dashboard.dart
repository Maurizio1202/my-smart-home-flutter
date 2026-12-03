
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_application_1/Pages/automation_page.dart';
import 'package:flutter_application_1/Pages/device_page.dart';
import 'package:flutter_application_1/Pages/energy_page.dart';
import 'package:flutter_application_1/Pages/homePage.dart';
import 'package:flutter_application_1/Pages/search_page.dart';
import 'package:flutter_application_1/Pages/security_page.dart';

class DashBoard extends StatefulWidget {

  const DashBoard({super.key,  this.initialIndex = 0});

  final int initialIndex; 
  
  @override
  State<DashBoard> createState() => DashBoardState();

}

class DashBoardState extends State<DashBoard> {

  int _index = 0; 
  final pages = [
    HomePage(),
    DevicePage(),
    SecurityPage(),
    EnergyPage(),
    AutomationPage(),
    SearchPage(),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          // stile dell'area di sistema sopra l'applicazione
          statusBarColor: Color.fromARGB(56, 0, 0, 0),
        ),
      ),
      // shows selected page
      body: pages[_index],
      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(
          // Navigation bar theme (style)
          height: 55,
          indicatorColor: Color.fromARGB(255, 255, 255, 255),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          backgroundColor: Color.fromARGB(56, 0, 0, 0),
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        ), // in main.dart
        child: ClipRect(                          //apply blur correctly to navbar
          child: BackdropFilter(
            filter: ImageFilter.blur(             //navbar blur
              sigmaX: 20.0,
              sigmaY: 20.0,
            ),
            child: Opacity(                       //navbar opacity index
              opacity: 1,
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (index) => setState(() => _index = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                    selectedIcon: Icon(Icons.home),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.device_hub_outlined),
                    label: 'Devices',
                    selectedIcon: Icon(Icons.device_hub),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.security_outlined),
                    label: 'Security',
                    selectedIcon: Icon(Icons.security),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.energy_savings_leaf_outlined),
                    label: 'Energy',
                    selectedIcon: Icon(Icons.energy_savings_leaf),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.auto_mode),
                    label: 'Automations',
                    selectedIcon: Icon(Icons.auto_mode_outlined),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.search_outlined),
                    label: 'Search',
                    selectedIcon: Icon(Icons.search),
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