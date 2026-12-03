import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import 'package:flutter_application_1/dataModel/weather_model.dart';
import 'package:flutter_application_1/services/weather_service.dart';
import 'package:flutter_swiper_view/flutter_swiper_view.dart';
import 'package:lottie/lottie.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'dart:math';

import '../../database/database_helper.dart';
import '../../dataModel/automation.dart';
import '../Tools/add_automation.dart';


class AutomationPage extends StatefulWidget {

  const AutomationPage({super.key});

  @override
  AutomationPageState createState() => AutomationPageState();
}

class AutomationPageState extends State<AutomationPage> {

  List<Automation> predefinedAutomations = [];
  List<Automation> personalAutomations = [];
  List<String> categoryList = [];
  Automation? firstAutomation;
  Random random = Random();
  final _weatherService = WeatherService('YOUR_OPENWEATHERMAP_API_KEY');
  Weather? _weather;

  // Colors list for container border
  final List<Color> borderColors = [
    Colors.blue,
    const Color.fromARGB(255, 205, 187, 21),
    Colors.green,
    Colors.blue,
    Colors.red,
    const Color.fromARGB(255, 255, 89, 0),
    const Color.fromARGB(255, 55, 0, 183),
    const Color.fromARGB(255, 0, 149, 255), 
  ];

  // Icons list
  final List<IconData> iconsList = [
    MdiIcons.lightbulbAutoOutline,
    MdiIcons.lightbulbNightOutline,
    MdiIcons.lockCheck,
    MdiIcons.airConditioner,
    MdiIcons.cctv,
    MdiIcons.powerSleep,
    MdiIcons.televisionOff,
    MdiIcons.fridge,
  ];
  
  //automation list based on weather forecast
  List<Automation> weatherAutomations = [
    //Luci
    Automation(
      name: 'Auto Luci A',
      category: 'Luci',
      triggerEvent: 'Rainy weather',
      action: 'Accendi le luci',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Luci B',
      category: 'Luci',
      triggerEvent: 'Sunny weather',
      action: 'Spegni le luci',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Luci C',
      category: 'Luci',
      triggerEvent: 'Stormy weather',
      action: 'Accendi le luci',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Luci D',
      category: 'Luci',
      triggerEvent: 'Cloudy weather',
      action: 'Accendi le luci',
      predefined: 0,
      status: 0,
    ),

    // Termostato
    Automation(
      name: 'Auto Temp A',
      category: 'Termostato',
      triggerEvent: 'Sunny weather',
      action: 'Abbassa la temperatura',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Temp B',
      category: 'Termostato',
      triggerEvent: 'Rainy weather',
      action: 'Alza la temperatura',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Automazione Temp C',
      category: 'Termostato',
      triggerEvent: 'Stormy weather',
      action: 'Alza la temperatura',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Temp D',
      category: 'Termostato',
      triggerEvent: 'Cloudy Weather',
      action: 'Abbassa la temperatura',
      predefined: 0,
      status: 0,
    ),
    //videocamera di sorveglianza
    Automation(
      name: 'Auto Cam A',
      category: 'Videocamera di Sorveglianza',
      triggerEvent: 'Stormy Weather',
      action: 'Attiva la videocamera',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Cam B',
      category: 'Videocamera di Sorveglianza',
      triggerEvent: 'Rainy Weather',
      action: 'Attiva la videocamera',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Cam C',
      category: 'Videocamera di Sorveglianza',
      triggerEvent: 'Sunny Weather',
      action: 'Disattiva la videocamera',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto Cam D',
      category: 'Videocamera di Sorveglianza',
      triggerEvent: 'Cloudy Weather',
      action: 'Attiva la videocamera',
      predefined: 0,
      status: 0,
    ),
    //porta
    Automation(
      name: 'Auto porta A',
      category: 'Porta',
      triggerEvent: 'Story Weather',
      action: 'Blocca la porta',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto porta B',
      category: 'Porta',
      triggerEvent: 'Sunny Weather',
      action: 'Sblocca la porta',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto porta C',
      category: 'Porta',
      triggerEvent: 'Rainy Weather',
      action: 'Blocca la porta',
      predefined: 0,
      status: 0,
    ),
    Automation(
      name: 'Auto porta D',
      category: 'Porta',
      triggerEvent: 'Cloudy Weather',
      action: 'Sblocca la porta',
      predefined: 0,
      status: 0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadAutomations();
    _fetchWeather(); 
  }

  // Caricamento dei dati dal database
  Future<void> _loadAutomations() async { 
    predefinedAutomations = await DatabaseHelper.instance.getAutomationLibrary();
    personalAutomations = await DatabaseHelper.instance.getPersonalAutomations();
    //get the available category of devices
    categoryList = await DatabaseHelper.instance.getCategories();
    if( personalAutomations.isNotEmpty){
      firstAutomation = personalAutomations[0];
    }
    setState(() {});
  }

  // Adds new Automation
  void _addAutomation(BuildContext context, Automation? presetAutomation) {
    //Passing predefined automation's parameters
    if(presetAutomation != null){
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddAutomationForm(
            name: 'My ${presetAutomation.name}',
            category: presetAutomation.category, 
            triggerEvent: presetAutomation.triggerEvent,
            action:  presetAutomation.action, 
            noParameters:  false,
          ) 
        ),
      ).then((_) {
        // sync automations after pop
        _loadAutomations();
      });
    }
    //Without predefined automation's parameters
    else{
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AddAutomationForm(noParameters:  true),
        ),
      ).then((_) {
        // sync automations after pop
        _loadAutomations();
      });
    }
  }

  void _deleteAutomation(String automationName) async{
    await DatabaseHelper.instance.deleteAutomationByName(automationName);
    //update app state
    setState(() {
    personalAutomations.removeWhere((automation) => automation.name == automationName);
    });
  }

  //fetch weather
  _fetchWeather() async {
    //get current city
    String cityName = await _weatherService.getCurrentCity();
    //get weather for current city
    try{
      final weather = await _weatherService.getWeather(cityName);
      setState(() {
        _weather = weather;
      });
    } catch (error) {
      // ignore: avoid_print
      print(error);
    } 
  }

  //returns a weather animation based on forecast
  String _getWeatherAnimation(String? mainCondition) {
    //sunny animation for default
    if(mainCondition == null) {
      return 'assets/Animations/sunnyAnimation.json';
    }
    switch(mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/Animations/cloudyAnimation.json';

      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/Animations/rainyAnimation.json';
      
      case 'thunderstorm':
        return 'assets/Animations/stormAnimation.json';
      
      case 'clear':
        return 'assets/Animations/sunnyAnimation.json';

      default:
        return 'assets/Animations/sunnyAnimation.json';
    }
  }

  //return one of four main weather condition based on forecast
  String _getWeatherCondition(String? mainCondition) {
    if(mainCondition == null) {
      return 'Sunny Weather';
    }
    switch(mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'Cloudy Weather';

      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'Rainy Weather';
      
      case 'thunderstorm':
        return 'Story Weather';
      
      case 'clear':
        return 'Sunny Weather';

      default:
        return 'Sunny Weather';
    }
  }

  //choses an automation based on the weather forrecast
  //Returns null if there are no categories matching the weather automation
  Automation? _choseWeatherAutomation(List<Automation> list, String? mainCondition, List<String> categoryList) {
    //get the weather condition
    String condition = _getWeatherCondition(mainCondition);
    //select an automation based on the available categories and the forrecast by filtering the list
    List<Automation> filteredList = list.where((automation) {
      return automation.triggerEvent == condition && categoryList.contains(automation.category);
    }).toList();
    //if filtered list is null return null
    if (filteredList.isEmpty) {
      return null;
    }
    // Select random automation from list
    final random = Random();
    final randomIndex = random.nextInt(filteredList.length); 
    return filteredList[randomIndex];  
  }

  //swith automation status
  void _switchStatus(String automationName) async {
    await DatabaseHelper.instance.switchAutomationStatus(automationName);
    //update page status
    setState(() {
      _loadAutomations();
    });

  }

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Automations'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Libreria',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey[800],
                ),
              ),
            ),
              const SizedBox(height: 15),
              // Container for predefined automations
              SizedBox(
                height: 330,      
                child: PageView.builder(
                  itemCount: predefinedAutomations.length + 1, // +1 for + make automation
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index % borderColors.length;
                    });
                  },
                  itemBuilder: (context, index) {
                    //add Automations with the first element of the list
                    if (index == 0) {
                      return GestureDetector(
                        onTap: () {
                          _addAutomation(context, null);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 1000),
                          margin: const EdgeInsets.symmetric(horizontal: 6.0),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 237, 237, 237),
                            border: Border.all(
                              color: borderColors[currentIndex],
                              width: 4.0,
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                            boxShadow: const [],
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    MdiIcons.plusCircle,
                                    color: Colors.blue,
                                    size: 80.0,
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    'Crea Automazione',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    } else {
                      final automation = predefinedAutomations[index - 1];
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 1000),
                        margin: const EdgeInsets.symmetric(horizontal: 6.0),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 237, 237, 237),
                          border: Border.all(
                            color: borderColors[currentIndex],
                            width: 4.0,
                          ),
                          borderRadius: BorderRadius.circular(12.0),
                          boxShadow: const [],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 15.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    automation.name.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: borderColors[currentIndex],
                                    ),
                                    textAlign: TextAlign.left,
                                  ),
                                  Icon(
                                    iconsList[index - 1],
                                    color: borderColors[currentIndex],
                                    size: 40.0,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Icon(
                                    MdiIcons.shapeOutline,
                                    color: borderColors[currentIndex],
                                    size: 24.0,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.black87,
                                        ),
                                        children: [
                                          const TextSpan(
                                            text: 'Categoria: ',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(
                                            text: automation.category,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.event,
                                    color: borderColors[currentIndex],
                                    size: 24.0,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.black87,
                                        ),
                                        children: [
                                          const TextSpan(
                                            text: 'Trigger Event: ',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(
                                            text: automation.triggerEvent,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.play_arrow,
                                    color: borderColors[currentIndex],
                                    size: 24.0,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.black87,
                                        ),
                                        children: [
                                          const TextSpan(
                                            text: 'Action: ',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(
                                            text: automation.action,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 30),
                              //copy automation parameters from predefined automations
                              Center(
                                child: IconButton(
                                  icon: const Icon(Icons.add_circle, color: Colors.green, size: 50),
                                  onPressed: () {
                                    _addAutomation(context, automation);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
              //Personal Automations Title
              const SizedBox(height: 40),
              const Divider(),
              const SizedBox(height: 40),
              Text(
                'My Automations',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey[800],
                ),
              ),
              const SizedBox(height: 15),
              //Personal Automations List
              //If there are no Automation to display show a warning
              personalAutomations.isEmpty ? 
              Center(
                child: Container(
                  width: 300,
                  height: 250,
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(12.0), 
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2), 
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 4), 
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Nessuna automazione personale',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              )
              //if there is only one element don't display the Swiper
              : personalAutomations.length == 1 ?
              Container(
                height: 315,
                width: 400,
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6.0,
                      offset: Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                        color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                        width: 4.0,
                      ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          firstAutomation?.name.toUpperCase() ?? '',           //?. returns null if firstAutomation is null otherwise otherwise toUpperCase()
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.left,
                        ),
                        const Spacer(),                                 
                        Padding(                                      
                          padding: const EdgeInsets.only(right: 15.0),   
                          child: Icon(
                              MdiIcons.robot,
                              color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                              size: 35.0,
                            ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          MdiIcons.shapeOutline,
                          color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                          size: 24.0,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                                color: Colors.black87,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Categoria: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: firstAutomation?.category,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.event,
                          color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                          size: 24.0,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                                color: Colors.black87,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Trigger Event: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: firstAutomation?.triggerEvent,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.play_arrow,
                          color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                          size: 24.0,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                                color: Colors.black87,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Action: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: firstAutomation?.action,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.power_settings_new,
                          color: firstAutomation?.status == 1 ? Colors.green : Colors.red,
                          size: 24.0,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                                color: Colors.black87,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Status: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                  TextSpan(
                                    text: firstAutomation?.status == 1 ? 'Attivo' : 'Disattivo',
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Switch(
                          value: firstAutomation?.status == 1,
                          onChanged: (bool value) {
                            _switchStatus(firstAutomation!.name);
                          },
                          activeColor: Colors.green,
                          inactiveThumbColor: Colors.red,
                          inactiveTrackColor: Colors.redAccent.withOpacity(0.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                        //Delete automation button
                        Center(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith<Color>(
                                (Set<WidgetState> states) {
                                  if (states.contains(WidgetState.hovered)) {
                                    return Colors.red.withOpacity(0.8); 
                                  } else if (states.contains(WidgetState.pressed)) {
                                    return Colors.red.withOpacity(0.9); 
                                  }
                                  return Colors.red; // Colore di sfondo normale
                                },
                              ),
                              foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
                              overlayColor: WidgetStateProperty.all<Color>(Colors.redAccent.withOpacity(0.2)),          //background color while presseing
                              side: WidgetStateProperty.all<BorderSide>(
                                const BorderSide(color: Colors.red, width: 2.0), // red border
                              ),
                              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.0), // Rounded border
                                ),
                              ),
                              padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
                                const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0), // Padding
                              ),
                              textStyle: WidgetStateProperty.all<TextStyle>(
                                const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            onPressed: () {
                              if(firstAutomation != null) {
                                _deleteAutomation(firstAutomation!.name);
                                _loadAutomations();
                              }
                            },
                            child: const Text('Elimina Automazione'),
                          ),
                        ),
                  ],
                ),
              )
              //Otherwise display Animation list with Swiper
              : SizedBox(
                height: 350,
                width: 400,
                child: Swiper(
                  itemHeight: 350,
                  itemWidth: 400,
                  layout: SwiperLayout.TINDER,                        
                  scrollDirection: Axis.horizontal,
                  itemCount: personalAutomations.length, 
                  itemBuilder: (BuildContext context, int index) {
                    final automation = personalAutomations[index];      // Get current automations index
                    return Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.0),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6.0,
                            offset: Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                              color: automation.status == 1 ? Colors.green : Colors.red,
                              width: 4.0,
                            ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                automation.name.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.left,
                              ),
                              const Spacer(),                                 //fills the space between text and icon
                              Padding(                                      
                                padding: const EdgeInsets.only(right: 15.0),   //adds right for icon
                                child: Icon(
                                    MdiIcons.robot,
                                    color: automation.status == 1 ? Colors.green : Colors.red,
                                    size: 35.0,
                                  ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                MdiIcons.shapeOutline,
                                color: automation.status == 1 ? Colors.green : Colors.red,
                                size: 24.0,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Categoria: ',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: automation.category,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.event,
                                color: automation.status == 1 ? Colors.green : Colors.red,
                                size: 24.0,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Trigger Event: ',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: automation.triggerEvent,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.play_arrow,
                                color: automation.status == 1 ? Colors.green : Colors.red,
                                size: 24.0,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Action: ',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: automation.action,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.power_settings_new,
                                color: automation.status == 1 ? Colors.green : Colors.red,
                                size: 24.0,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Status: ',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                        TextSpan(
                                          text: automation.status == 1 ? 'Attivo' : 'Disattivo',
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              Switch(
                                value: automation.status == 1,
                                onChanged: (bool value) {
                                  _switchStatus(automation.name);
                                },
                                activeColor: Colors.green,
                                inactiveThumbColor: Colors.red,
                                inactiveTrackColor: Colors.redAccent.withOpacity(0.5),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                              //bottone per eliminare automazione
                              Center(
                                child: ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.resolveWith<Color>(
                                      (Set<WidgetState> states) {
                                        if (states.contains(WidgetState.hovered)) {
                                          return Colors.red.withOpacity(0.8); 
                                        } else if (states.contains(WidgetState.pressed)) {
                                          return Colors.red.withOpacity(0.9); 
                                        }
                                        return Colors.red; // Colore di sfondo normale
                                      },
                                    ),
                                    foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
                                    overlayColor: WidgetStateProperty.all<Color>(Colors.redAccent.withOpacity(0.2)),         
                                    side: WidgetStateProperty.all<BorderSide>(
                                      const BorderSide(color: Colors.red, width: 2.0),
                                    ),
                                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15.0), 
                                      ),
                                    ),
                                    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
                                      const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0), 
                                    ),
                                    textStyle: WidgetStateProperty.all<TextStyle>(
                                      const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  onPressed: () {
                                    _deleteAutomation(automation.name);
                                    _loadAutomations();
                                  },
                                  child: const Text('Elimina Automazione'),
                                ),
                              ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              const Divider(),
              const SizedBox(height: 40),
              //manage your automations accounting for external events
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,  
                children: [
                  Icon(
                    Icons.bolt,
                    size: 28,  
                    color: Colors.blueAccent,  
                  ),
                  SizedBox(width: 8),  
                  Text(
                    'Meteo',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // city
                      Text(
                        _weather?.cityName ?? "Caricamento...",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,  
                        ),
                      ),
                      // animation
                      SizedBox(
                        width: 180, 
                        height: 180,
                        child: Lottie.asset(_getWeatherAnimation(_weather?.mainCondition)),
                      ),
                      // temperature
                      Text(
                        _weather?.temperature != null ? '${_weather?.temperature.round()}°C' : 'no info',
                        style: const TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 228, 133, 7), 
                        ),
                      ),
                      // conditions
                      Text(
                        _weather?.mainCondition ?? "",
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.blueGrey,  
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                if( _weather?.temperature != null)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),  
                    child: Text(
                      'Crea un\'automazione in base agli eventi meteorologici',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500, 
                        color: Color.fromARGB(255, 32, 32, 32),
                      ),
                    ),
                  ),
                const SizedBox(height: 30),
                //if there are devices available for weather based animations display the create animation button
                if( _weather?.temperature != null)
                  if (_choseWeatherAutomation(weatherAutomations, _weather?.mainCondition, categoryList) != null ) 
                    Center(
                      child: SizedBox(
                        width: 240,  
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,  
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),  
                            ),
                            elevation: 5.0,  
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(12.0),  
                            child: Text(
                              'Crea Automazione',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          onPressed: () {
                            //create preset automation based on weather conditions
                            Automation automation = _choseWeatherAutomation(weatherAutomations, _weather?.mainCondition, categoryList) as Automation;
                            _addAutomation(context, automation); 
                          }
                        ),
                      ),
                    ),
                //otherwise display a warning message
                if (_choseWeatherAutomation(weatherAutomations, _weather?.mainCondition, categoryList) == null || _weather?.temperature == null) 
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),  
                    child: Center(
                      child: Text(
                        'Non sono presenti device per creare un\'automazione in base alle condizioni meteo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500, 
                          color: Color.fromARGB(255, 32, 32, 32),
                        ),
                      ),
                    ),
                  )
            ],
          ),
        ),
      ),
    );
  }
}
