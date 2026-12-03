import 'package:flutter/material.dart';
import '../../../dataModel/device.dart';
import 'package:provider/provider.dart';
import 'device_provider.dart';
import 'status_widget.dart';

Widget buildRadioOption(
    String value, String groupValue, ValueChanged<String?> onChanged) {
  return Row(
    children: [
      Radio<String>(
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
      ),
      Text(value),
    ],
  );
}

Future<void> confirmDelete(BuildContext context, int index) async {
  final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);

  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Conferma Eliminazione'),
        content: Text('Sei sicuro di voler eliminare questo dispositivo?'),
        actions: [
          TextButton(
            onPressed: () {
              deviceProvider.removeDevice(index);
              // Logica per eliminare il record dal DB
              Navigator.of(context).pop();
            },
            child: Text('Elimina'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Annulla'),
          ),
        ],
      );
    },
  );
}

Future<void> updateDevice(BuildContext context, int index) async {
  final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);
  TextEditingController nameController = TextEditingController();

  Device od = deviceProvider.devices[index];
  String status = mapSystemStatusToUserStatus(od);
  Device nd = Device(
    name: od.name,
    category: od.category,
    temperature: od.temperature,
    status: status,
    energyClass: od.energyClass,
    isPrimary: od.isPrimary
  );

  nameController.text = od.name ?? ''; // Assicurati che il valore non sia null

  Statuswidget sw = Statuswidget();

  if (od.category == 'Porta') {
    sw.selectedStatusDoor = status;
    sw.selectedEnery = od.energyClass!;
  } else if (od.category == 'Luci') {
    sw.selectedStatusLight = status;
    sw.selectedEnery = od.energyClass!;
  } else if (od.category == 'Termostato') {
    sw.selectedTemp = od.temperature ?? 0.0;
    sw.selectedStatusTerm = od.status!;
    sw.selectedEnery = od.energyClass!;
  } else if (od.category == 'Televisore') {
    sw.selectedStatusTV = status;
    sw.selectedEnery = od.energyClass!;
  } else if (od.category == 'Frigorifero') {
    sw.selectedTempFreez = od.temperature ?? 0.0;
    sw.selectedStatusFreez = od.status!;
    sw.selectedEnery = od.energyClass!;
  } else if (od.category == 'Videocamera di Sorveglianza') {
    sw.selectedStatusCamera = status;
    sw.selectedEnery = od.energyClass!;
  }else if (od.category == 'Allarme') {
    sw.selectedStatusAlarm = od.status!;
    sw.selectedEnery = od.energyClass!;
  }else if (od.category == 'Sensore di Movimento') {
    sw.selectedStatusMoove = od.status!;
    sw.selectedEnery = od.energyClass!;
  }

  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Modifica Dispositivo'),
        content: SizedBox(
          height: 200,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      decoration:
                          InputDecoration(hintText: 'Nome del dispositivo'),
                      controller: nameController,
                    ),
                    SizedBox(height: 16),
                    if (od.category == 'Luci') sw.statusLuci(setState),
                    if (od.category == 'Termostato')
                      sw.statusTermostato(setState),
                    if (od.category == 'Televisore')
                      sw.statusTelevisore(setState),
                    if (od.category == 'Frigorifero') sw.statusFrigo(setState),
                    if (od.category == 'Videocamera di Sorveglianza')
                      sw.statusCamera(setState),
                    if (od.category == 'Sensore di Movimento')
                      sw.statusMooveSensor(setState),
                    if (od.category == 'Porta') sw.statusPorta(setState),
                    if (od.category == 'Allarme') sw.statusAlarm(setState),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {

              //Controlli:
              //controllo che non sia vuoto
              if (nameController.text.isEmpty) {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Errore'),
                      content: const Text('Per favore indica il nome del dispositivo'),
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

              //Controllo che il dispositivo non esiste già:
              List<Device> deviceList = deviceProvider.devices;
              nameController.text = nameController.text.trimLeft().trimRight();
              bool nemeExists = deviceList.any(
                  (element) => element.name == nameController.text.trimRight().trimLeft() && element.name != deviceList[index].name!.trimLeft().trimRight(),
                );

                if (nemeExists) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Errore'),
                        content: const Text('Device già presente nel sistema'),
                        actions: <Widget>[
                          TextButton(
                            child: const Text('OK'),
                            onPressed: () {
                              Navigator.of(context).pop();  // Close the error dialog
                            },
                          ),
                        ],
                      );
                    },
                  );
                  // Stop further execution
                  return;
                }


              nd.name = nameController.text;
              nd.status = mapUserStatusToSystemStatus(getStatusForType(od.category!, sw));
              nd.temperature =
                  (od.category == 'Frigorifero' || od.category == 'Termostato')
                      ? sw.selectedTempFreez
                      : null;

              deviceProvider.updateDevice(index, nd);
              deviceProvider.createNotification(nd);
              Navigator.of(context).pop();
            },
            child: Text('SALVA'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('ANNULLA'),
          ),
        ],
      );
    },
  );
}

String getStatusForType(String category, Statuswidget sw) {
  switch (category) {
    case 'Porta':
      return sw.selectedStatusDoor;
    case 'Luci':
      return sw.selectedStatusLight;
    case 'Termostato':
      return sw.selectedStatusTerm;
    case 'Televisore':
      return sw.selectedStatusTV;
    case 'Frigorifero':
      return sw.selectedStatusFreez;
    case 'Videocamera di Sorveglianza':
      return sw.selectedStatusCamera;
    case 'Sensore di Movimento':
      return sw.selectedStatusMoove;
    case 'Allarme':
      return sw.selectedStatusAlarm;
    default:
      return '';
  }
}

double? estimateConsumption(
    String category, String energyClass, String status) {
  double baseConsumption; // Consumo base in watt
  // Logica per stimare il consumo basata sulla categoria, classe energetica e stato.
  // Determina il consumo base in base alla categoria
  switch (category) {
    case 'Frigorifero':
      baseConsumption = 150.0;
      break;
    case 'Termostato':
      baseConsumption = 200.0;
      break;
    case 'Televisore':
      baseConsumption = 100.0;
      break;
    case 'Luci':
      baseConsumption = 60.0;
      break;
    case 'Videocamera di Sorveglianza':
      baseConsumption = 50.0;
      break;
    case 'Sensore di Movimento':
      baseConsumption = 10.0;
      break;
    case 'Porta':
      baseConsumption = 10.0;
      break;
    case 'Allarme':
      baseConsumption = 10.0;
      break;
    default:
      return 0.0; // Se la categoria non è riconosciuta, ritorna null
  }

  // Modifica del consumo in base alla classe energetica
  switch (energyClass) {
    case 'A++':
      baseConsumption *= 0.7; // Classe molto efficiente
      break;
    case 'A+':
      baseConsumption *= 0.85; // Classe efficiente
      break;
    case 'A':
      baseConsumption *= 1.0; // Classe standard
      break;
    case 'B':
      baseConsumption *= 1.2; // Classe meno efficiente
      break;
    case 'C':
      baseConsumption *= 1.5; // Classe inefficiente
      break;
    default:
      baseConsumption *=
          1.0; // Se la classe energetica non è riconosciuta, non cambia nulla
  }

  String unifiedStatus = mapUserStatusToSystemStatus(status);
  // Modifica del consumo in base allo stato del dispositivo
  if (unifiedStatus == 'Spento') {
    return baseConsumption * 0.1; // Consumo ridotto per lo stato di standby
  } else if (unifiedStatus == 'Acceso') {
    return baseConsumption; // Consumo normale
  } else {
    return 0.0; // Stato non riconosciuto, ritorna null
  }
}

String mapUserStatusToSystemStatus(String userStatus) {
    switch (userStatus) {
      case 'Accese':
      case 'Acceso':
      case 'Aperta':
      case 'Accesa':
        return 'Acceso'; // Stato standard interno
      case 'Spente':
      case 'Spento':
      case 'Chiusa':
      case 'Spenta':
        return 'Spento'; // Stato standard interno
      default:
        return userStatus; // Gestisci eventuali altri casi
    }
  }
String mapSystemStatusToUserStatus(Device od) {
    if(od.status=="Acceso"){
      if(od.category=="Luci"){
        return "Accese";
      }
      if(od.category=="Videocamera di Sorveglianza" || od.category=="Televisore"){
        return "Accesa";
      }
      if(od.category=="Porta"){
        return "Aperta";
      }
      return "Acceso";
    }
    if(od.status=="Spento"){
      if(od.category=="Luci"){
        return "Spente";
      }
      if(od.category=="Videocamera di Sorveglianza" || od.category=="Televisore"){
        return "Spenta";
      }
      if(od.category=="Porta"){
        return "Chiusa";
      }
      return "Spento";
    }
    return od.status!;
    

  }
