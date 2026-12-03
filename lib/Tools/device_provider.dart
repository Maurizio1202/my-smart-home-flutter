import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dataModel/app_notification.dart';
import 'package:flutter_application_1/dataModel/category_notification.dart';
import '../../dataModel/device.dart';
import '../../database/database_helper.dart';
import 'utils.dart'; // Import corretto del DatabaseHelper

class DeviceProvider extends ChangeNotifier {
  List<Device> _devices = [];
  List<String> notificationList = [];
  List<CategoryNotification> categoryNotificationList = [];
  Map<int, Timer> _deviceTimers =
      {}; // Mappa per tenere traccia dei timer attivi

  Map<String, double> consume = {};

  List<Device> get devices => _devices;

  bool isTimerActiveForDevice(int deviceIndex) {
    return _deviceTimers.containsKey(deviceIndex);
  }

  void setDeviceStatus(int index, String status) {
    _devices[index].status = status;
    notifyListeners(); // Notifica i listener che lo stato è cambiato
  }

  // Metodo per caricare tutti i dispositivi dal database
  Future<void> loadDevicesFromDatabase() async {
    final db = DatabaseHelper.instance;
    _devices = await db.getAllDevices();
    if (_devices.isNotEmpty) {
      Device d = new Device();
      for (d in _devices) {
        consume.putIfAbsent(d.name!,
            () => estimateConsumption(d.category!, d.energyClass!, d.status!)!);
      }
    }
    for (var element in _devices) {
      print('Device: ${element.name}');
    }
    notifyListeners(); // Notifica i listener che la lista è stata aggiornata
  }

  // Aggiunge un dispositivo sia in memoria che nel database
  Future<void> addDevice(Device device) async {
    final db = DatabaseHelper.instance;
    await db.insertDevice(device); // Inserisce il dispositivo nel database
    _devices.add(device);
    consume.putIfAbsent(
        device.name!,
        () => estimateConsumption(
            device.category!, device.energyClass!, device.status!)!);
    createNotificationInsert(device);
    notifyListeners(); // Notifica i listener che la lista è cambiata
  }

  // Rimuove un dispositivo sia in memoria che nel database
  Future<void> removeDevice(int index) async {
    final db = DatabaseHelper.instance;
    final device = _devices[index];
    await db.deleteDevice(device.name!); // Rimuove il dispositivo dal database
    _devices.removeAt(index);
    consume.remove(device.name);
    notifyListeners();
  }

  // Aggiorna un dispositivo sia in memoria che nel database
  Future<void> updateDevice(int index, Device newDevice) async {
    final db = DatabaseHelper.instance;
    Device oldDevice = _devices[index];
    await db.updateDevice(oldDevice,newDevice); // Assicurati che questo metodo aggiorni correttamente il nome nel DB
    _devices[index] = newDevice;
    consume.remove(newDevice.name);
    consume.putIfAbsent(
        newDevice.name!,
        () => estimateConsumption(
            newDevice.category!, newDevice.energyClass!, newDevice.status!)!);
    notifyListeners(); // Questo è corretto
}


  //imposta un timer per un dispotivo
  void setTimerForDevice(int deviceIndex, int totalSeconds) {
    if (deviceIndex < 0 || deviceIndex >= _devices.length) {
      return;
    }

    final device = _devices[deviceIndex];

    // Annulla un timer esistente per il dispositivo se presente
    _deviceTimers[deviceIndex]?.cancel();

    // Imposta un nuovo timer
    final timer = Timer(Duration(seconds: totalSeconds), () {
      // Cambia lo stato del dispositivo
      device.status = device.status == 'Acceso' ? 'Spento' : 'Acceso';

      // Aggiorna il dispositivo nel database
      updateDevice(deviceIndex, device);

      // Mostra un messaggio di feedback
      print(
          'Il timer è scaduto: stato del dispositivo ${device.name} cambiato a ${device.status}');

      // Annulla il timer
      _deviceTimers.remove(deviceIndex);
      notifyListeners(); // Notifica i listener che il timer è scaduto
    });

    _deviceTimers[deviceIndex] = timer;
    notifyListeners();
  }

  void cancelTimerForDevice(int deviceIndex) {
    if (deviceIndex < 0 || deviceIndex >= _devices.length) {
      return;
    }

    // Annulla il timer se esiste
    _deviceTimers[deviceIndex]?.cancel();
    _deviceTimers.remove(deviceIndex);

    notifyListeners();
  }

  void createNotificationInsert(Device d) {
    final db = DatabaseHelper.instance;
    AppNotification notification = AppNotification(
        text: 'Il device: ${d.name} è stato inserito correttamente',
        categoryNotify: 'Inserimento',
        categoryDevice: d.category!,
        time: DateTime.now(),
        device: d.name!);
    db.insertNotification(notification);
  }

  void createNotification(Device d) async {
    final db = DatabaseHelper.instance;
    categoryNotificationList = await _loadCategoryNotificationList();
    for (var element in categoryNotificationList) {
      element.device = element.device.trimRight();
      if (element.device == d.name) {
        if (d.status == "Acceso" && element.macroCategory == "Accensione") {
          AppNotification notification = AppNotification(
              text: 'Il device: ${d.name}, è stato acceso correttamente',
              categoryNotify: element.name,
              categoryDevice: d.category!,
              time: DateTime.now(),
              device: d.name!);
          db.insertNotification(notification);
          return;
        } else if (d.status == "Spento" && element.macroCategory == "Spegnimento") {
          AppNotification notification = AppNotification(
              text: 'Il device: ${d.name} è stato spento correttamente',
              categoryNotify: element.name,
              categoryDevice: d.category!,
              time: DateTime.now(),
              device: d.name!);
          db.insertNotification(notification);
          return;
        }
      }
    }
    //Se ho visitato tutta la mappa e non c'è il dispositivo che cercavo allora significa che non c'è una categoria personalizzata e metto il
    // messaggio base
    if (d.status == "Acceso") {
      AppNotification notification = AppNotification(
        text: 'Il device: ${d.name} è stato acceso correttamente',
        categoryNotify: 'Accensione',
        categoryDevice: d.category!,
        time: DateTime.now(),
        device: d.name!);
      db.insertNotification(notification);
      return;
    } else if (d.status == "Spento") {
      AppNotification notification = AppNotification(
        text: 'Il device: ${d.name} è stato spento correttamente',
        categoryNotify: 'Spegnimento',
        categoryDevice: d.category!,
        time: DateTime.now(),
        device: d.name!);
      db.insertNotification(notification);
      return;
    }
  }

  Future<List<CategoryNotification>> _loadCategoryNotificationList() async {
    final db = DatabaseHelper.instance;
    categoryNotificationList = await db.getAllCustomCategoryNotify();
    return categoryNotificationList;
  }
}