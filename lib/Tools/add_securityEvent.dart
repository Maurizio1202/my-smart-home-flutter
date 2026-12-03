import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

import '../../database/database_helper.dart';
import '../dataModel/securityEvent.dart';


class AddSecurityEvent extends StatefulWidget {


  const AddSecurityEvent({
    super.key
  });

  @override
  AddSecurityEventState createState() => AddSecurityEventState();
}


class AddSecurityEventState extends State<AddSecurityEvent> {

  List<String> devices = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  File? _selectedFile;
  String? _device;
  String? _notification;
  String? _multimedia;
  String? _category;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Caricamento dei dati dal database
  Future<void> loadData() async { 
    devices = await DatabaseHelper.instance.getAllActiveSecurityDevicesNames();
    setState(() {});
  }

  // Add the security event to the database
  Future<void> _addNewSecurityEvent() async {  
    
    if (_device != null) {
      final dbHelper = DatabaseHelper.instance;
      String? _category = await dbHelper.getCategoryFromDevice(_device!);

      if (_category != null) {
        _multimedia = _selectedFile?.path;
        SecurityEvent securityEvent = SecurityEvent(
          device: _device!,
          category: _category,
          notification: _notification!,
          time: DateTime.now(),
          multimedia: _multimedia,
        );
        print(securityEvent);
        await DatabaseHelper.instance.insertSecurityEvent(securityEvent);
      } else {
        print("Category not found for device: $_device");
      }
    } else {
      print("Device is null, cannot create SecurityEvent.");
    }
  }

  Future<String?> saveFileToSecurityEventsDirectory(File file) async {
    try {
      final directory = await getApplicationDocumentsDirectory(); // Directory dei documenti dell'app
      final securityEventsDirectory = Directory('${directory.path}/Images/securityEvents');
      
      // Crea la directory se non esiste
      if (!await securityEventsDirectory.exists()) {
        await securityEventsDirectory.create(recursive: true);
      }

      // Genera un nome unico per il file
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(file.path)}';
      final filePath = '${securityEventsDirectory.path}/$fileName';

      // Copia il file nella nuova posizione
      await file.copy(filePath);

      return filePath;
    } catch (e) {
      print('Error saving file to securityEvents directory: $e');
      return null;
    }
  }

  Future<void> _selectPicture() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final savedFilePath = await saveFileToSecurityEventsDirectory(File(pickedFile.path));
      if (savedFilePath != null) {
        setState(() {
          _selectedFile = File(savedFilePath);
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final savedFilePath = await saveFileToSecurityEventsDirectory(File(pickedFile.path));
      if (savedFilePath != null) {
        setState(() {
          _selectedFile = File(savedFilePath);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Nuovo SecurityEvent',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        //if there are no devices don't display form to add SecurityEvent
        child: devices.isEmpty? 
        Center(
          child: Card(
            color: Colors.white,
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(32.0),
              constraints: const BoxConstraints(maxWidth: 350),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.0),
                        image: const DecorationImage(
                          image: AssetImage('assets/Images/securityEvents/securityCover.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Non sono presenti device di sicurezza.",
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                            elevation: 2.0,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10.0),
                            child: Text(
                              'Indietro',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        )
      //otherwise display form
      : Form(
          key: _formKey,
          child: Center(
            child: Card(
              color: Colors.white,
              elevation: 8,
              child: Container(
                padding: const EdgeInsets.all(20.0),
                constraints: const BoxConstraints(maxWidth: 350),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0),
                          image: const DecorationImage(
                            image: AssetImage('assets/Images/securityEvents/securityCover.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Crea un SecurityEvent!",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Inserisci i parametri del SecurityEvent.",
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        onChanged: (String? newValue) async {
                          // Get category of selected device
                          final dbHelper = DatabaseHelper.instance;
                          print(newValue);
                          String? cat = await dbHelper.getCategoryFromDevice(newValue);
                          setState(() {
                            _device = newValue;
                            _category = cat;
                          });
                        },
                        onSaved: (String? newValue) {
                          _device = newValue;
                        },
                        decoration: InputDecoration(
                          labelText: 'Device',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        dropdownColor: Colors.white,
                        items: devices.map<DropdownMenuItem<String>>((String device) {
                          return DropdownMenuItem<String>(
                            value: device,  //devices[0],
                            child: Text(device),
                          );
                        }).toList(),
                        hint: const Text('Seleziona un device'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Seleziona un device';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                      //show image picker if device chosen belongs to cctv category
                      if ( _category == 'Videocamera di Sorveglianza' )
                      Container(
                        padding: const EdgeInsets.all(5.0),
                        child: Column(
                          children: [
                            const Center(
                              child: Text(
                                'Registra dalla telecamera scelta',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            Container(
                              height: 250,
                              color: Colors.black,
                              child: Center(
                                child: _selectedFile == null
                                    ? const Text(
                                        'Nessun video selezionato',
                                        style: TextStyle(color: Colors.white),
                                      )
                                    : _selectedFile!.path.endsWith('.mp4')
                                        ? Text('Video selezionato: ${_selectedFile!.path}')
                                        : Image.file(_selectedFile!),
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            //buttons to record
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: _takePhoto,
                                        icon: const Icon(Icons.camera_alt),
                                        label: const Text('Scatta Foto  '),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: _selectPicture,
                                        icon: const Icon(Icons.video_library),
                                        label: const Text('Seleziona Foto'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Inserisci una notifica';
                          }
                          if (value.length > 40) {
                            return 'Notifica troppo lunga';
                          }
                          return null;
                        },
                        onSaved: (value) => _notification = value,
                        decoration: InputDecoration(
                          labelText: 'Notifica',
                          hintText: 'Inserisci la notifica',
                          prefixIcon: const Icon(Icons.warning_amber),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 35),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                            elevation: 2.0,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10.0),
                            child: Text(
                              'Crea SecurityEvent',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              _formKey.currentState?.save();
                              _addNewSecurityEvent();
                              Navigator.pop(context);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}