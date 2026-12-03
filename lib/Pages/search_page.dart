import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/dashboard.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import '../database/database_helper.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  SearchPageState createState() => SearchPageState();
}

class SearchPageState extends State<SearchPage> {
  String keyword = '';
  String selectedCategory = 'Tutte';
  String selectedType = 'Entrambi';

  List<String> categories = [
    'Tutte',
    'Luci',
    'Videocamera di Sorveglianza',
    'Sensore di Movimento',
    'Televisore',
    'Porta',
    'Termostato',
    'Frigorifero',
    'Allarme'
  ];

  List<String> types = [
    'Entrambi',
    'Dispositivi',
    'Eventi'
  ];

  Future<List<Map<String, dynamic>>> _getSearchResults() async {
    if (selectedCategory == 'Tutte') {
      var devices = await DatabaseHelper.instance.searchDevices(keyword);
      var events = await DatabaseHelper.instance.searchSecurityEvents(keyword);

      devices = devices.map((device) => {...device, 'type': 'device'}).toList();
      events = events.map((event) => {...event, 'type': 'event'}).toList();

      // Get active devices
      var activeDevices = devices.where((device) => device['status'] == 'Acceso').toList();

      // Filter events by active devices
      var filteredEvents = events.where((event) {
        return activeDevices.any((device) =>
        device['name'] == event['device'] &&
            device['category'] == event['category']
        );
      }).toList();

      if (selectedType == 'Dispositivi') {
        return [...devices];
      } else if (selectedType == 'Eventi') {
        return filteredEvents;
      } else {
        return [...devices, ...filteredEvents];
      }
    } else {
      var results = await DatabaseHelper.instance.searchDevicesByCategory(keyword, selectedCategory);
      results = results.map((device) => {...device, 'type': 'device'}).toList();

      // Get active devices
      var activeDevices = results.where((device) => device['status'] == 'Acceso').toList();

      if (selectedType == 'Dispositivi') {
        return activeDevices;
      } else if (selectedType == 'Eventi') {
        var events = await DatabaseHelper.instance.searchSecurityEvents(keyword);
        var filteredEvents = events.where((event) {
          return activeDevices.any((device) =>
          device['name'] == event['device'] &&
              device['category'] == event['category']
          );
        }).toList();
        return filteredEvents;
      } else {
        var events = await DatabaseHelper.instance.searchSecurityEvents(keyword);
        var filteredEvents = events.where((event) {
          return activeDevices.any((device) =>
          device['name'] == event['device'] &&
              device['category'] == event['category']
          );
        }).toList();
        return [...activeDevices, ...filteredEvents];
      }
    }
  }

  IconData _getSecondaryIcon(String category) {
    switch (category) {
      case 'Luci':
        return Icons.lightbulb;
      case 'Videocamera di Sorveglianza':
        return Icons.videocam;
      case 'Sensore di Movimento':
        return Icons.sensors;
      case 'Televisore':
        return Icons.tv;
      case 'Porta':
        return Icons.door_back_door_outlined;
      case 'Termostato':
        return Icons.thermostat;
      case 'Frigorifero':
        return Icons.kitchen;
      case 'Allarme':
        return Icons.alarm;
      default:
        return Icons.device_hub;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(4.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20), // Aggiunge spazio tra l'AppBar e il TextField
              TextField(
                onChanged: (value) {
                  setState(() {
                    keyword = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Inserisci parola chiave',
                  labelStyle: const TextStyle(color: Colors.black, fontSize: 14.0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.teal),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                ),
                style: const TextStyle(fontSize: 14.0),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Text(
                      'Filtra categorie dispositivo:',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 3,
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedCategory,
                      dropdownColor: Colors.white,
                      elevation: 16,
                      style: const TextStyle(color: Colors.indigoAccent, fontSize: 14.0),
                      items: categories.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          selectedCategory = newValue!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Text(
                      'Cerca dispositivi e/o eventi:',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 1,
                    child: DropdownButton<String>(
                      value: selectedType,
                      dropdownColor: Colors.white,
                      elevation: 16,
                      style: const TextStyle(color: Colors.indigoAccent, fontSize: 14.0),
                      items: types.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          selectedType = newValue!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _getSearchResults(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'Nessun risultato trovato',
                        style: TextStyle(color: Colors.grey, fontSize: 18.0),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      var item = snapshot.data![index];
                      bool isEvent = item['type'] == 'event';
                      IconData secondaryIcon = _getSecondaryIcon(item['category'] ?? '');

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isEvent ? Icons.event : Icons.device_hub,
                                color: isEvent ? Colors.redAccent : Colors.indigoAccent,
                              ),
                              const SizedBox(width: 8.0),
                              Icon(
                                secondaryIcon,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          title: Text(
                            isEvent
                                ? 'Evento: ${item['device'] ?? 'Nome non disponibile'}'
                                : 'Dispositivo: ${item['name'] ?? 'Nome non disponibile'}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Categoria: ${item['category'] ?? 'N/A'}'),
                              Text(
                                isEvent
                                    ? 'Notifica: Dettaglio non disponibile, clicca per scoprirlo'
                                    : 'Consumo: Dettaglio non disponibile, clicca per scoprirlo'
                              ),
                            ],
                          ),
                          onTap: () {
                            if (isEvent) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const DashBoard(initialIndex: 2),
                                ),
                              );
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const DashBoard(initialIndex: 1),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}