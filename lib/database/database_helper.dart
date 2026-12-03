import 'package:flutter_application_1/dataModel/category_notification.dart';
import 'package:flutter_application_1/dataModel/app_notification.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';
import '../../dataModel/device.dart';
import '../../dataModel/automation.dart';
import '../dataModel/securityEvent.dart';


class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async => _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    return openDatabase(
      join(await getDatabasesPath(), 'my_database.db'),
      onCreate: createAndInsert,
      version: 1,
    );
  }

  Future<void> createAndInsert(Database db, int version) async {

    await db.execute('''
      CREATE TABLE category(
        name TEXT NOT NULL PRIMARY KEY
      );
    ''');
    await db.execute('''
      CREATE TABLE device(
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        status TEXT NOT NULL,
        temperature REAL NULL,
        energyClass TEXT NOT NULL,
        isPrimary INTEGER NULL,
        FOREIGN KEY (category) REFERENCES category(name) ON UPDATE RESTRICT ON DELETE RESTRICT,
        PRIMARY KEY (name, category)
      );
    ''');

    await db.execute('''
      CREATE TABLE securityEvent(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        device TEXT NOT NULL,
        category TEXT NOT NULL,
        notification TEXT,
        time TEXT NOT NULL,
        multimedia TEXT NULL,
        FOREIGN KEY (device, category) REFERENCES device(name, category) ON UPDATE CASCADE ON DELETE CASCADE
      );
    ''');
    
    await db.execute('''
      CREATE TABLE categoryNotification(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        device TEXT,
        macroCategory TEXT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE notification(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device TEXT NOT NULL,
        categoryNotify TEXT NOT NULL,
        categoryDevice TEXT NOT NULL,
        text TEXT NOT NULL,
        time TEXT NOT NULL,
        FOREIGN KEY (device) REFERENCES device(name) ON UPDATE CASCADE ON DELETE CASCADE
        FOREIGN KEY (categoryNotify) REFERENCES categoryNotification(name) ON UPDATE CASCADE ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE automation(
        name TEXT NOT NULL PRIMARY KEY,
        category TEXT NOT NULL,
        triggerEvent TEXT NOT NULL,
        action TEXT NOT NULL,
        predefined INTEGER DEFAULT 0,
        status INTEGER,
        FOREIGN KEY (category) REFERENCES category(name) ON UPDATE CASCADE ON DELETE CASCADE
      );
    ''');

    await db.rawInsert('''
    INSERT INTO category(name) VALUES
      ('Luci'),
      ('Videocamera di Sorveglianza'),
      ('Sensore di Movimento'),
      ('Televisore'),
      ('Porta'),
      ('Termostato'),
      ('Frigorifero'),
      ('Allarme');
    ''');

    await db.rawInsert('''
      INSERT INTO device(name, category, status, temperature, energyClass, isPrimary) VALUES
        ('Luci Ingresso', 'Luci', 'Acceso', NULL, 'A+', NULL),
        ('Luci Giardino', 'Luci', 'Acceso', NULL, 'A++', NULL),
        ('Telecamera Garage', 'Videocamera di Sorveglianza', 'Acceso', NULL, 'B', NULL),
        ('Telecamera Cancello', 'Videocamera di Sorveglianza', 'Acceso', NULL, 'C', NULL),
        ('Sensore Movimento Cancello', 'Sensore di Movimento', 'Acceso', NULL, 'A', NULL),
        ('Sensore Movimento Interno', 'Sensore di Movimento', 'Spento', NULL, 'B', NULL),
        ('LG 55', 'Televisore', 'Acceso', NULL, 'D', NULL),
        ('Monitor 27', 'Televisore', 'Spento', NULL, 'E', NULL),
        ('Porta Smart', 'Porta', 'Acceso', NULL, 'G', NULL),
        ('Cancello', 'Porta', 'Acceso', NULL, 'E', NULL),
        ('Allarme Porta', 'Allarme', 'Acceso', NULL, 'A+++', NULL),
        ('Allarme Giardino', 'Allarme', 'Spento', NULL, 'B', NULL),
        ('Termostato principale', 'Termostato', 'Acceso', 19.00, 'C', NULL),
        ('Termostato secondario', 'Termostato', 'Spento', 22.50, 'B', NULL),
        ('Frigo LG', 'Frigorifero', 'Acceso', 3.00, 'D', NULL),
        ('Frigo Cantina', 'Frigorifero', 'Acceso', 4.25, 'B', NULL);
    '''); 

    await db.rawInsert('''
      INSERT INTO categoryNotification(name, device, macroCategory) VALUES
        ('Accensione',NULL,NULL),
        ('Spegnimento',NULL,NULL),
        ('Inserimento',NULL,NULL);
    ''');

    await db.rawInsert('''
        INSERT INTO automation(name, category, triggerEvent, action, predefined, status) VALUES
        ('Accendi Luci', 'Luci', 'Tramonto', 'Turn On Lights', 1, 0),
        ('Spegni Luci', 'Luci', 'Alba', 'Turn Off Lights', 1, 0),
        ('Auto-Lock', 'Porta', 'Orario tra 1:00 / 5:00', 'Auto-Lock Door', 1, 0),
        ('Cooling', 'Termostato', 'Temperatura esterna > 29°C', 'Set temperature at 21°C', 1, 0),
        ('Night Vision', 'Videocamera di Sorveglianza', 'Scarse Condizioni di Luce', 'Turn On InfraRed', 1, 0),
        ('Efficiency', 'Sensore di Movimento', 'Movimento non rilevato', 'Attivare Low Power Mode', 1, 0),
        ('Auto Sleep', 'Televisore', 'Schermo acceso da più di 6h', 'Put device to Sleep Mode', 1, 0),
        ('Auto Cooling', 'Frigorifero', 'Temperatura interna > 5°', 'Activate Auto Cooling', 1, 0);
    ''');

    await db.rawInsert('''
        INSERT INTO securityEvent(device, category, notification, time, multimedia) VALUES
        ('Telecamera Garage', 'Videocamera di Sorveglianza', 'Veicolo Rilevato', '2024-06-10 10:23:33.156985', 'assets/Images/securityEvents/securityFootage01.jpg'),
        ('Telecamera Cancello', 'Videocamera di Sorveglianza', 'Movimento Rilevato', '2024-06-15 10:23:45.123456', 'assets/Images/securityEvents/securityFootage02.jpg'),
        ('Sensore Movimento Interno', 'Sensore di Movimento', 'Presenza Rilevata', '2024-06-24 11:14:33.321654', NULL),
        ('Sensore Movimento Interno', 'Sensore di Movimento', 'Animale Rilevato', '2024-06-05 06:55:22.369852', NULL),
        ('Telecamera Cancello', 'Videocamera di Sorveglianza', 'Individuo Rilevato', '2024-06-12 22:22:12.214587', 'assets/Images/securityEvents/securityFootage03.jpg'),
        ('Sensore Movimento Cancello', 'Sensore di Movimento', 'Movimento Rilevato', '2024-06-10 09:11:00.487456', NULL),
        ('Sensore Movimento Cancello', 'Sensore di Movimento', 'Movimento Rilevato', '2024-06-18 19:11:58.365812', NULL),
        ('Telecamera Cancello', 'Videocamera di Sorveglianza', 'Persona Rilevata', '2024-06-22 15:20:44.124578', 'assets/Images/securityEvents/securityFootage04.jpg');
  ''');
  }


  //Parsing functions
  DateTime parseDate(String dateStr) {
    final DateFormat format = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    return format.parse(dateStr);
  }

  String formatDate(DateTime date) {
    final DateFormat format = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    return format.format(date);
  }

  Future<String> check() async {
  final db = await database;
  var result = await db.rawQuery('SELECT * FROM automation WHERE predefined = 1');
  if (result.isNotEmpty) {
    return result.toString();
  } else {
    return 'No results found';
  }
}


  // Insetrtion functions

  Future<void> insertDevice(Device device) async {
    final db = await database;
    await db.insert(
      'device',
      device.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertSecurityEvent(SecurityEvent securityEvent) async {

  final db = await database;
  await db.insert(
    'securityEvent',
    {
      'device': securityEvent.device,
      'notification': securityEvent.notification,
      'category': securityEvent.category,
      'time': formatDate(securityEvent.time),
      'multimedia': securityEvent.multimedia,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
  }


  Future<void> insertAutomation(Automation automation) async {

    final db = await database;
    await db.insert(
      'automation',
      automation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertCategoryNotification(CategoryNotification newCategory) async {
  final db = await database;
  try {
    print('Inserting category: ${newCategory.toString()}');
    await db.insert(
      'categoryNotification',
      newCategory.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  } catch (e) {
    print('Error inserting category: $e');
  }
}

  Future<void> insertNotification(AppNotification newNotification) async {

    final db = await database;
    await db.insert(
      'notification',
      newNotification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }


  //Get functions

  // retrieves all the Devices from the database
  Future<List<Device>> getAllDevices() async {
  final db = await database;
  final List<Map<String, Object?>> deviceMaps = await db.query('device');
    return deviceMaps.map((deviceMap) {
      return Device(
        name: deviceMap['name'] as String,
        category: deviceMap['category'] as String,
        temperature: deviceMap['temperature'] != null 
          ? (deviceMap['temperature'] is String 
            ? double.tryParse(deviceMap['temperature'] as String) 
            : (deviceMap['temperature'] as num).toDouble())
          : null,
        status: deviceMap['status'] as String,
        energyClass: deviceMap['energyClass'] as String,
        isPrimary: deviceMap['isPrimary'] as int?,
      );
    }).toList();
  }

  Future<List<CategoryNotification>> getAllCategoryNotify() async {
    final db = await database;
    final List<Map<String, Object?>> categoryNotificationMap = await db.query('categoryNotification');

    return categoryNotificationMap.map((map) {
      return CategoryNotification(
        id: map['id'] as int,
        name: map['name'] as String,
        device: map['device'] as String,
        macroCategory: map['macroCategory'] as String,
      );
    }).toList();
  }

  Future<List<CategoryNotification>> getAllCustomCategoryNotify() async {
    final db = await database;
    final List<Map<String, Object?>> categoryNotificationMap = await db.query(
      'categoryNotification',
      where: 'name NOT IN (?, ?, ?)',
      whereArgs: ['Accensione', 'Spegnimento', 'Inserimento'],
    );

    return categoryNotificationMap.map((map) {
      return CategoryNotification(
        id: map['id'] as int,
        name: map['name'] as String,
        device: map['device'] as String,
        macroCategory: map['macroCategory'] as String,
      );
    }).toList();
  }

  Future<List<CategoryNotification>> getAllMasterCategoryNotify() async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query(
    'categoryNotification',
    where: 'name = ? OR name = ?',
    whereArgs: ['Accensione', 'Spegnimento'],);

  // Controlla i dati per eventuali valori null
  return List.generate(maps.length, (i) {
    final map = maps[i];
    return CategoryNotification(
      name: map['name'] as String? ?? '', // Gestisci il caso in cui 'name' è null
      device: map['device'] as String? ?? '', // Gestisci il caso in cui 'device' è null
      macroCategory: map['macroCategory'] as String? ?? '', // Gestisci il caso in cui 'macroCategory' è null
    );
  });
}




  Future<List<AppNotification>> getAllNotification() async {
    final db = await database;
    final List<Map<String, Object?>> notificationMap = await db.query('notification');

    return notificationMap.map((map) {
      return AppNotification(
        id: map['id'] as int?,
        text: map['text'] as String,
        categoryNotify: map['categoryNotify'] as String,
        categoryDevice: map['categoryDevice'] as String,
        time: DateTime.parse(map['time'] as String),
        device: map['device'] as String,
      );
    }).toList();
  }

  //update category
  Future<int> updateCustomCategory(String oldName, String newName, String? newDevice, String? newMacroCategory) async {
    final db = await database;
    Map<String, dynamic> updatedValues = {
      'name': newName,
      'device': newDevice,
      'macroCategory': newMacroCategory,
    };
    updatedValues.removeWhere((key, value) => value == null);

    return await db.update(
      'categoryNotification',
      updatedValues, 
      where: 'name = ?',  
      whereArgs: [oldName],
    );
  }


  //updates the Device
  Future<void> updateDevice(Device oldDevice, Device newDevice) async {
    print('Ho aggiorntao il record nel db con campo name ${oldDevice.name}, con il nome ${newDevice.name}');
    final db = await database;
    await db.update(
      'device',
      newDevice.toMap(),
      where: 'name = ?',
      whereArgs: [oldDevice.name],
    );
  }

  Future<void> updateDevicePrimary(String deviceName, int isPrimary) async {
    final db = await database;

    await db.update(
      'device',
      {'isPrimary': isPrimary}, 
      where: 'name = ?',        
      whereArgs: [deviceName],  
    );
  }


  //retrieves the device by its name
  Future<Device?> getDeviceByName(String deviceName) async {
    
    final db = await database;
    final List<Map<String, Object?>> result = await db.query(
      'device',  
      where: 'name = ?',  
      whereArgs: [deviceName],
    );
    if (result.isNotEmpty) {
      return Device(
        name: result[0]['name'] as String,
        category: result[0]['category'] as String,
        temperature: result[0]['temperature'] != null ? result[0]['temperature'] as double : null,
        status: result[0]['status'] as String,
        energyClass: result[0]['energyClass'] as String,
        isPrimary: result[0]['isPrimary'] != null ? result[0]['isPrimary'] as int : 0,
      );
    } else {
      return null;
    }
  }

  //retrieves all device names
  Future<List<String>> getDeviceNames() async {

    final db = await database;
    final List<Map<String, Object?>> categoryMap = await db.query(
      'device',
      columns: ['name'],
      distinct: true,
    );
    return categoryMap.map((map) => map['name'] as String).toList();
  }

  //retrieves the category of the specified device
  Future<String?> getCategoryFromDevice(String? deviceName) async {

    final db = await database;
    final List<Map<String, Object?>> securityDeviceMap = await db.query(
      'device',
      where: 'name = ?',
      whereArgs: [deviceName],
    );
    if(securityDeviceMap.isNotEmpty) {
      return securityDeviceMap.first['category'] as String?;
    }
    else {
      return null;
    }
  }


  // retrieves all Device (suitable for security events) names from the database 
  Future<List<String>> getAllActiveSecurityDevicesNames() async {
    final db = await database;
    final List<Map<String, dynamic>> securityDeviceMap = await db.rawQuery('''
      SELECT name
      FROM device
      WHERE (device.category = 'Videocamera di Sorveglianza' OR device.category = 'Sensore di Movimento')
            AND (device.status = 'Acceso');
    ''');
    final List<String> securityDeviceNames = securityDeviceMap.map((device) => device['name'] as String).toList();
    //delete duplicates
    return securityDeviceNames.toSet().toList();
  }

  // retrieves all security events for devices that are 'Attivo'
  Future<List<SecurityEvent>> getAllSecurityEvents() async {
    final db = await database;

    final List<Map<String, dynamic>> securityEventsMap = await db.rawQuery('''
      SELECT *
      FROM securityEvent
      JOIN device ON securityEvent.device = device.name
      WHERE device.status = 'Acceso';
    ''');
    
    return securityEventsMap.map((eventMap) {
      return SecurityEvent(
        id: eventMap['id'] as int,
        device: eventMap['device'] as String,
        category: eventMap['category'] as String,
        notification: eventMap['notification'] as String,
        time: DateTime.parse(eventMap['time'] as String),
        multimedia: eventMap['multimedia'] as String?,
      );
    }).toList();
  }
  
  //retrieves all security events related to the device with deviceName
  Future<List<SecurityEvent?>> getSecurityEventByDevice(String deviceName) async {
    final db = await database;
    final List<Map<String, Object?>> securityEventMap = await db.query(
      'securityEvent',
      where: 'device = ?',
      whereArgs: [deviceName],
    );
    return List.generate(securityEventMap.length, (i) {
      return SecurityEvent(
        id: securityEventMap[i]['id'] as int,
        device: securityEventMap[i]['device'] as String,
        category: securityEventMap[i]['category'] as String,
        notification: securityEventMap[i]['notification'] as String,
        time: parseDate(securityEventMap[i]['time'] as String),
        multimedia: securityEventMap[i]['multimedia'] as String?, 
      );
    });
  }

  //checks if there are any CCTVs in the db
  //returns true if there are CCTVs in the db
  Future<bool> checkForCCTVs() async {

    final db = await database;
    final List<Map<String, dynamic>> cctvsMap = await db.rawQuery('''
      SELECT *
      FROM device
      WHERE device.category = 'Videocamera di Sorveglianza' AND device.status = 'Acceso';
    ''');

    return cctvsMap.isNotEmpty;
  }


  //retrieves all automations related to the device with deviceName
  Future<List<Automation>> getPersonalAutomations() async {

    final db = await database;
    final List<Map<String, Object?>> automationMap = await db.query(
      'automation',
      where: 'predefined = ?',
      whereArgs: [0], 
    );
    return List.generate(automationMap.length, (i) {
      return Automation(
        name: automationMap[i]['name'] as String,
        category: automationMap[i]['category'] as String,
        triggerEvent: automationMap[i]['triggerEvent'] as String,
        action: automationMap[i]['action'] as String,
        predefined: automationMap[i]['predefined'] as int, 
        status: automationMap[i]['status'] as int,
      );
    });
  }


  //retrieves the library of predefined automations
  Future<List<Automation>> getAutomationLibrary() async {

    final db = await database;
    final List<Map<String, Object?>> automationLibraryMap = await db.query(
    'automation',
    where: 'predefined = ?',
    whereArgs: [1], 
    );
    print(automationLibraryMap);
    return List.generate(automationLibraryMap.length, (i) {
      return Automation(
        name: automationLibraryMap[i]['name'] as String,
        category: automationLibraryMap[i]['category'] as String,
        triggerEvent: automationLibraryMap[i]['triggerEvent'] as String,
        action: automationLibraryMap[i]['action'] as String,
        predefined: automationLibraryMap[i]['predefined'] as int, 
        status: automationLibraryMap[i]['status'] as int,
      );
    });
  }


  //retrieves all devices within the specified category
  Future<List<Device?>> getSecurityEventByCategory(String category) async {

    final db = await database;
    final List<Map<String, Object?>> deviceByCategoryMap = await db.query(
      'securityEvent',
      where: 'category = ?',
      whereArgs: [category],
    );
    return List.generate(deviceByCategoryMap.length, (i) {
      return Device(
        name: deviceByCategoryMap[i]['name'] as String,
        category: deviceByCategoryMap[i]['category'] as String,
        temperature: deviceByCategoryMap[i]['temperature'] as double, 
        status: deviceByCategoryMap[i]['status'] as String, 
        energyClass: deviceByCategoryMap[i]['status'] as String, 
      );
    });
  }

  //retrieves all kind of Categories for the devices
  Future<List<String>> getCategories() async {

    final db = await database;
    final List<Map<String, Object?>> categoryMap = await db.query(
      'device',
      columns: ['category'],
      distinct: true,
    );
    return categoryMap.map((map) => map['category'] as String).toList();
  }


  //Delete Functions

  //Delete device by name
  Future<void> deleteDevice(String deviceName) async {

    final db = await database;
    await db.delete(
      'device',
      where: 'name = ?',
      whereArgs: [deviceName],
    );
  }

  //Delete a securityEvent
  Future<void> deleteSecurityEventsByID(int id) async {

    final db = await database;
    await db.delete(
      'securityEvent',
      where: 'id = ?',
      whereArgs: [id],
    );
  }



  //Delete all automation related to a particular device
  Future<void> deleteAutomationByName(String automationName) async {
  
    final db = await database;
    await db.delete(
      'automation',
      where: 'name = ?',
      whereArgs: [automationName],
    );
  }
  
  Future<void> deleteCustomCategory(String name) async {
  
    final db = await database;
    await db.delete(
      'categoryNotification',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  //check for duplicate notifications category
  //returns true if there is a duplicate
  Future<bool> checkDuplicateNotification(String deviceName, String macroCategory) async {

    final db = await database;
    final List<Map<String, dynamic>> categoryMap = await db.rawQuery('''
      SELECT *
      FROM categoryNotification
      WHERE device = ? AND macroCategory = ?
        ''', 
      [deviceName, macroCategory]);
    print(categoryMap);
    return categoryMap.isNotEmpty;
  }


  //check for active Security Devies
  //returns true if there are devices suitable
  Future<bool> checkForSecurityDevice() async {

    final db = await database;
    final List<Map<String, dynamic>> categoryMap = await db.rawQuery('''
      SELECT *
      FROM device
      WHERE (device.category = 'Videocamera di Sorveglianza' OR device.category = 'Sensore di Movimento') 
            AND device.status = 'Acceso';
    ''');

    return categoryMap.isNotEmpty;
  }

  // Metodo per cercare dispositivi in base a una parola chiave
  Future<List<Map<String, dynamic>>> searchDevices(String keyword) async {
    final db = await database;
    return db.query(
      'device',
      where: "name LIKE ? OR category LIKE ?",
      whereArgs: ['%$keyword%', '%$keyword%'],
    );
  }

  // Metodo per cercare eventi di sicurezza in base a una parola chiave
  Future<List<Map<String, dynamic>>> searchSecurityEvents(String keyword) async {
    final db = await database;
    return db.query(
      'securityEvent',
      where: "notification LIKE ? OR device LIKE ?",
      whereArgs: ['%$keyword%', '%$keyword%'],
    );
  }


  // Metodo per cercare i dispositivi sulla base della loro categoria
  Future<List<Map<String, dynamic>>> searchDevicesByCategory(String keyword, String category) async {
    final db = await database;
    return await db.query(
      'device',
      where: "name LIKE ? AND category = ?",
      whereArgs: ['%$keyword%', category],
    );
  }

  //sets automation status to the opposite of the actual status
  Future<void> switchAutomationStatus(String automationName) async {
    final db = await database;
    // gets the actual automaiton status
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT status FROM automation WHERE name = ?
    ''', [automationName]);

    if (result.isNotEmpty) {
      // switch status
      int currentStatus = result.first['status'];
      int newStatus = currentStatus == 0 ? 1 : 0;

      // updated automation status
      await db.rawUpdate('''
        UPDATE automation
        SET status = ?
        WHERE name = ?
      ''', [newStatus, automationName]);
    }
  }


}