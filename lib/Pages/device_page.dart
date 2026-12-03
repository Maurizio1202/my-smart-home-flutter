import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import 'package:flutter_application_1/database/database_helper.dart';
import 'package:provider/provider.dart';
import '../../../dataModel/device.dart';
import '../Tools/device_provider.dart';
import '../Tools/utils.dart';
import '../Tools/status_widget.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  DevicePageState createState() => DevicePageState();
}

class DevicePageState extends State<DevicePage> {
  List<int> selectedDevices = [];

  @override
  void initState() {
    super.initState();
    loadSelectedDevices();
  }

  void loadSelectedDevices() {
    final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);
    selectedDevices = deviceProvider.devices
        .asMap()
        .entries
        .where((entry) => entry.value.isPrimary == 1)
        .map((entry) => entry.key)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final deviceProvider = Provider.of<DeviceProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Devices'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'I tuoi dispositivi:',
              style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey[800],
              ), // Aumenta la dimensione del testo
            ),
            Expanded(
              child: deviceProvider.devices.isEmpty ? 
              const Center(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60.0, bottom: 60.0), 
                    child: Text(
                      'Non possiedi device. Aggiungine uno cliccando sul tasto in basso a destra',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              )
                  : GridView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  childAspectRatio: 1.25,
                ),
                itemCount: deviceProvider.devices.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                selectedDevices.contains(index)
                                    ? Icons.star
                                    : Icons.star_border,
                                color: selectedDevices.contains(index)
                                    ? const Color(0xFFF9A825)
                                    : Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (selectedDevices.contains(index)) {
                                    selectedDevices.remove(index);
                                    DatabaseHelper.instance.updateDevicePrimary(deviceProvider.devices[index].name!, 0);
                                    deviceProvider.devices[index].isPrimary = 0;
                                  } else {
                                    if (selectedDevices.length < 3) {
                                      selectedDevices.add(index);
                                      DatabaseHelper.instance.updateDevicePrimary(deviceProvider.devices[index].name!, 1);
                                      deviceProvider.devices[index].isPrimary = 1;
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Puoi selezionare solo 3 dispositivi principali.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                });
                              },
                            ),
                            Expanded(
                              child: Text(
                                'Dispositivo: ${deviceProvider.devices[index].name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12.0),
                        Expanded(
                          child: _showDevice(deviceProvider.devices[index], context, index),
                        ),
                        const SizedBox(height: 12.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            PopupMenuButton(
                              color: Colors.white,
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  child: const Icon(Icons.delete),
                                  onTap: () async {
                                    await Future.delayed(const Duration(milliseconds: 100));
                                    confirmDelete(context, index);
                                  },
                                ),
                                PopupMenuItem(
                                  child: const Icon(Icons.update),
                                  onTap: () async {
                                    await Future.delayed(const Duration(milliseconds: 100));
                                    updateDevice(context, index);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final deviceData = await _getDevice(context, deviceProvider);
          if (deviceData != null) {
            Device d = Device(
                name: deviceData['name']!,
                status: mapUserStatusToSystemStatus(deviceData['status']!),
                category: deviceData['type']!,
                energyClass: deviceData['energy']!,
                isPrimary: 0
            );

            if (deviceData.containsKey('statusTemp')) {
              d.temperature = double.parse(deviceData['statusTemp']!);
            }

            Provider.of<DeviceProvider>(context, listen: false).addDevice(d);
          }
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<Map<String, String>?> _getDevice(BuildContext context, DeviceProvider deviceProvider) async {
    final nameController = TextEditingController();
    String selectedType = '';
    Statuswidget sw = Statuswidget();

    return showDialog<Map<String, String>?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('Inserisci un nuovo dispositivo'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                          hintText: 'Nome del dispositivo'),
                      controller: nameController,
                    ),
                    sw.ErrorMessageName(),
                    const SizedBox(height: 16),
                    const Text(
                      'Seleziona la tipologia:',
                      style: TextStyle(fontSize: 16),
                    ),
                    Wrap(
                      children: [
                        buildRadioOption('Porta', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption('Allarme', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption('Luci', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption('Termostato', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption('Televisore', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption('Frigorifero', selectedType, (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        }),
                        buildRadioOption(
                            'Videocamera di Sorveglianza', selectedType,
                                (value) {
                              setState(() {
                                selectedType = value!;
                              });
                            }),
                        buildRadioOption('Sensore di Movimento', selectedType,
                                (value) {
                              setState(() {
                                selectedType = value!;
                              });
                            }),
                      ],
                    ),
                    sw.ErrorMessageType(),
                    if (selectedType == 'Luci') sw.statusLuci(setState),
                    if (selectedType == 'Termostato')
                      sw.statusTermostato(setState),
                    if (selectedType == 'Televisore')
                      sw.statusTelevisore(setState),
                    if (selectedType == 'Frigorifero')
                      sw.statusFrigo(setState),
                    if (selectedType == 'Videocamera di Sorveglianza')
                      sw.statusCamera(setState),
                    if (selectedType == 'Sensore di Movimento')
                      sw.statusCamera(setState),
                    if (selectedType == 'Porta') sw.statusPorta(setState),
                    if (selectedType == 'Allarme') sw.statusAlarm(setState),
                    sw.selectionEnergy(setState),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    nameController.text = nameController.text.trimLeft().trimRight();
                    String nameControllertoUp = nameController.text.toUpperCase();

                    if (nameController.text.length > 18) {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Errore'),
                          content: const Text(
                              'Il nome del dispositivo non può superare i 18 caratteri'),
                          actions: <Widget>[
                            TextButton(
                              child: const Text('OK'),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                          ],
                        );
                      },
                    );
                    return;
                  }
                    for(var element in deviceProvider.devices){
                      if(element.name!.toUpperCase()==nameControllertoUp){
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Errore'),
                              content: const Text(
                                  'Device già presente nel sistema'),
                              actions: <Widget>[
                                TextButton(
                                  child: const Text('OK'),
                                  onPressed: () {
                                    Navigator.of(context)
                                        .pop(); // Chiude la modale di errore
                                  },
                                ),
                              ],
                            );
                          },
                        );
                        return;
                      }
                    }
                    if (nameController.text.isEmpty) {
                      setState(() {
                        sw.showErrorName = true;
                      });
                    } else if (selectedType.isEmpty) {
                      setState(() {
                        sw.showErrorType = true;
                      });
                    } else if (getStatusForType(selectedType, sw).isEmpty) {
                      setState(() {
                        sw.showErrorStatus = true;
                      });
                    } else if (sw.selectedEnery.isEmpty) {
                      setState(() {
                        sw.showErrorEnergy = true;
                      });
                    }

                    if (nameController.text.isNotEmpty &&
                        selectedType.isNotEmpty &&
                        getStatusForType(selectedType, sw).isNotEmpty &&
                        sw.selectedEnery.isNotEmpty) {
                      Map<String, String> result;

                      if (selectedType == 'Frigorifero') {
                        result = {
                          'name': nameController.text,
                          'type': selectedType,
                          'statusTemp': sw.selectedTempFreez.toStringAsFixed(2),
                          'energy': sw.selectedEnery,
                          'status': sw.selectedStatusFreez
                        };
                      } else if (selectedType == 'Termostato') {
                        result = {
                          'name': nameController.text,
                          'type': selectedType,
                          'statusTemp': sw.selectedTemp.toStringAsFixed(2),
                          'energy': sw.selectedEnery,
                          'status': sw.selectedStatusTerm
                        };
                      } else {
                        result = {
                          'name': nameController.text,
                          'type': selectedType,
                          'status': getStatusForType(selectedType, sw),
                          'energy': sw.selectedEnery,
                        };
                      }
                      Navigator.of(context).pop(result);
                    }
                  },
                  child: const Text('SALVA'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _showDevice(Device d, BuildContext context, int index) {
    final deviceProvider = Provider.of<DeviceProvider>(context);

    double? consumption = deviceProvider.consume[d.name!];

    return RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.copyWith(fontSize: 17),
        children: [
          const TextSpan(
            text: 'Categoria: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '${d.category}\n',
          ),
          const TextSpan(
            text: 'Status: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '${d.status}\n',
          ),
          const TextSpan(
            text: 'Energy Class: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '${d.energyClass}\n',
          ),
          const TextSpan(
            text: 'Consumo: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '${consumption?.toStringAsFixed(2) ?? 'N/A'} KW/h\n',
          ),
          if (d.category == 'Termostato' || d.category == 'Frigorifero')
            const TextSpan(
              text: 'Temp ° C: ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          if (d.category == 'Termostato' || d.category == 'Frigorifero')
            TextSpan(
              text: '${d.temperature?.toStringAsFixed(2) ?? 'N/A'}\n',
            ),
        ],
      ),
    );
  }
}