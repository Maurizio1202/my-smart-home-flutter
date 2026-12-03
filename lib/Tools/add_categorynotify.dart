import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/device_page.dart';
import 'package:flutter_application_1/dataModel/category_notification.dart';
import 'package:flutter_application_1/dataModel/device.dart';

import '../database/database_helper.dart';
import 'status_widget.dart';

class AddCategoryNotify extends StatefulWidget {
  const AddCategoryNotify({super.key});

  @override
  AddCategoryNotifyState createState() => AddCategoryNotifyState();
}

class AddCategoryNotifyState extends State<AddCategoryNotify> {
  List<CategoryNotification> masterCategoryList = [];
  List<CategoryNotification> customCategoryList = [];
  List<Device> devicesList = [];
  String? _selectedMasterCategory = "-"; // Trattino come valore predefinito
  final nameController = TextEditingController();
  Statuswidget sw = Statuswidget();
  String selectedDevice = '';
  Map<String, String> map = {};
  List<String> deviceList = ["-"];
  String? deviceName = "-";

  @override
  void initState() {
    super.initState();
    _loadCategoryNotifications();
    _loadDevices();
  }
  
  Future<void> _loadCategoryNotifications() async {
    masterCategoryList = await DatabaseHelper.instance.getAllMasterCategoryNotify();
    customCategoryList = await DatabaseHelper.instance.getAllCustomCategoryNotify();
    setState(() {});
  }

  Future<void> _loadDevices() async {
    List<String> fetchedDeviceList = await DatabaseHelper.instance.getDeviceNames();
    deviceList = ["-"]; // Ripristina l'elenco con il trattino come primo elemento
    deviceList.addAll(fetchedDeviceList.toSet().toList()); // Aggiungi i device recuperati
    setState(() {});
  }

  Future<bool> _checkDuplicateNotification(String deviceName, String macroCategory) async {
    final dbHelper = DatabaseHelper.instance;
    return await dbHelper.checkDuplicateNotification(deviceName, macroCategory);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Gestisci le tue categorie',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 80,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Le tue categorie: ',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: customCategoryList.isEmpty
                  ? const Center(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 60.0, bottom: 60.0), 
                          child: Text(
                            'Non possiedi notifiche personalizzate. Aggiungine una cliccando sul tasto in basso a destra',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80, top: 20.0),
                      itemCount: customCategoryList.length,
                      itemBuilder: (context, index) {
                        return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.0),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25.0),
                          child: Container(
                            color: Colors.white,
                            child: ListTile(
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: const Icon(Icons.delete),
                                    onTap: () async {
                                      await Future.delayed(const Duration(milliseconds: 100));
                                      _confirmDeleteCustomCategory(context, index);
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Icon(Icons.update),
                                    onTap: () async {
                                      await Future.delayed(const Duration(milliseconds: 100));
                                      _updateCustomCategory(context, index);
                                    },
                                  ),
                                ],
                              ),
                              title: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Categoria: ',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700],),
                                    ),
                                    const WidgetSpan(
                                      child: SizedBox(height: 20),
                                    ),
                                    TextSpan(
                                      text: customCategoryList[index].name,
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                              subtitle: RichText(
                                text: TextSpan(
                                  children: [
                                    const WidgetSpan(
                                      child: SizedBox(height: 20),
                                    ),
                                    TextSpan(
                                      text: 'Device collegato: ',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700],),
                                    ),
                                    TextSpan(
                                      text: '${customCategoryList[index].device}\n',
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                    const WidgetSpan(
                                      child: SizedBox(height: 20), 
                                    ),
                                    TextSpan(
                                      text: 'Macro Categoria: ',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700],),
                                    ),
                                    TextSpan(
                                      text: customCategoryList[index].macroCategory,
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
          nameController.clear();
          _selectedMasterCategory = "-"; 
          deviceName = "-";
          await _addNewCategoryNotify(context);
          _loadCategoryNotifications();
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<Map<String, String>?> _addNewCategoryNotify(BuildContext context) {
    //se in deviceList non ci sta nessun elemento allora ci sta solo un elemento deviceList[1] = '-'
    if(deviceList.length == 1) {
      return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Non sono presenti device'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DevicePage(),
                    ),
                  ).then((_) {
                    Future.delayed(const Duration(milliseconds: 200), () {
                      // sync securityEvents register after pop
                      _loadDevices();
                    });
                  });
                },
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_circle, size: 60, color: Colors.blue),
                      SizedBox(height: 10), 
                      Text('Aggiungi un Device'),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
);
    }

    return showDialog<Map<String, String>?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('Inserisci una nuova categoria'),
              content: SizedBox(
                width: double.maxFinite,
                height: 500,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: _selectedMasterCategory,
                        onChanged: (String? masterCategory) {
                          setState(() {
                            _selectedMasterCategory = masterCategory;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Macro Categoria',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: "-",
                            child: Text('-'),
                          ),
                          ...masterCategoryList.map<DropdownMenuItem<String>>(
                              (CategoryNotification masterCategory) {
                            return DropdownMenuItem<String>(
                              value: masterCategory.name,
                              child: Text(masterCategory.name),
                            );
                          }),
                        ],
                        hint: const Text('Seleziona una macro categoria'),
                        validator: (value) {
                          if (value == "-") {
                            return 'Seleziona una macro categoria';
                          }
                          return null;
                        },
                        isExpanded: true,
                      ),
                      const SizedBox(height: 40),
                      const Text('Nome della nuova categoria di notifiche:',
                        style: TextStyle(fontSize: 16),),
                      TextField(
                        decoration: const InputDecoration(
                            hintText: 'Nome della nuova categoria'),
                        controller: nameController,
                      ),
                      sw.ErrorMessageName(),
                      const SizedBox(height: 45),
                      DropdownButtonFormField<String>(
                        value: deviceName,
                        onChanged: (String? newValue) {
                          setState(() {
                            deviceName = newValue;
                          });
                        },
                        onSaved: (String? newValue) {
                          deviceName = newValue;
                        },
                        decoration: InputDecoration(
                          labelText: 'Devices',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        items: deviceList.map<DropdownMenuItem<String>>((String device) {
                          return DropdownMenuItem<String>(
                            value: device,
                            child: Text(
                              device,
                              overflow: TextOverflow.ellipsis, // Troncamento del testo se troppo lungo
                            ),
                          );
                        }).toList(),
                        hint: const Text('Seleziona un device'),
                        isExpanded: true, // Permette al dropdown di occupare tutto lo spazio disponibile
                        validator: (value) {
                          if (value == null || value=="-") {
                            return 'Seleziona un device';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      //Controlli:
                      Center(
                        child: ElevatedButton(
                          onPressed: () async {

                            //Controllo se esiste già un notifica con stessa macrocategoria e stesso device
                            if(await _checkDuplicateNotification(deviceName!, _selectedMasterCategory!)) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Categoria già presente'),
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
                              return; // Ferma l'esecuzione se la macro categoria non è valida
                            }
                            //Controllo che ha selezionato la macro categoria:
                            if (_selectedMasterCategory == "-" || _selectedMasterCategory == null) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Per favore indica una macro categoria'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; // Ferma l'esecuzione se la macro categoria non è valida
                            }

                            //Controllo che la categoria che inserisce non sia già presente
                            String nameCategoryTrim = nameController.text.trimRight().trimLeft();

                            if (nameCategoryTrim.isEmpty) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Per favore indica la categoria'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; // Ferma l'esecuzione se la macro categoria non è valida
                            }

                            bool categoryExists = customCategoryList.any(
                              (element) => element.name == nameCategoryTrim,
                            );

                            if (categoryExists) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Categoria già presente nel sistema'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; // Ferma l'esecuzione se la categoria esiste già
                            }
                            //Controllo che la categoria che inserisce non sia una di default
                            if (nameCategoryTrim == "Accensione" || nameCategoryTrim == "Spegnimento" || nameCategoryTrim == "Inserimento") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Non puoi inserire come nome della tua categoria una di deafult del sistema'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; // Ferma l'esecuzione se la categoria esiste già
                            }
                            //Controllo che il nome non sia troppo lungo
                            if (nameCategoryTrim.length>30) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Nome della categoria troppo lungo'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; // Ferma l'esecuzione se la categoria esiste già
                            }
                            //Controllo che i campi non siano vuoti
                            if(deviceName == "-"){
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Errore'),
                                    content: const Text('Per favore indica un device'),
                                    actions: <Widget>[
                                      TextButton(
                                        child: const Text('OK'),
                                        onPressed: () {
                                          Navigator.of(context).pop();  // Chiude la modale di errore
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                              return; 
                            }
                            if (nameController.text.isNotEmpty) {
                              CategoryNotification newCategory = CategoryNotification(
                                name: nameCategoryTrim,
                                device: deviceName!,
                                macroCategory: _selectedMasterCategory!,
                              );
                              await DatabaseHelper.instance.insertCategoryNotification(newCategory);
                              Navigator.of(context).pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.blue, 
                            backgroundColor: Colors.white, 
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            textStyle: const TextStyle(fontSize: 18), 
                          ),
                          child: const Text('Salva'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCustomCategory(BuildContext context, int index) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Conferma Eliminazione'),
          content: const Text('Sei sicuro di voler eliminare questa categoria?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annulla'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Elimina'),
              onPressed: () async {
                await DatabaseHelper.instance.deleteCustomCategory(customCategoryList[index].name);
                setState(() {
                  customCategoryList.removeAt(index);
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateCustomCategory(BuildContext context, int index) {
    TextEditingController localNameController = TextEditingController();
    localNameController.text = customCategoryList[index].name;
    String _selectedMasterCategory = customCategoryList[index].macroCategory;
    String? deviceName = customCategoryList[index].device;

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifica la tua categoria'),
          content: SizedBox(
            height: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Nome della categoria:'),
                      TextField(
                        decoration: const InputDecoration(hintText: 'Nome della categoria'),
                        controller: localNameController,
                      ),
                      const SizedBox(height: 16),
                      const Text('Macro Categoria:'),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<CategoryNotification>(
                        value: masterCategoryList.firstWhere(
                          (category) =>
                              category.name == _selectedMasterCategory,
                          orElse: () => masterCategoryList.isNotEmpty
                              ? masterCategoryList[0]
                              : masterCategoryList[0],
                        ),
                        onChanged: (CategoryNotification? newValue) {
                          setState(() {
                            _selectedMasterCategory = newValue!.name;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Seleziona una macro categoria',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        items: masterCategoryList
                            .map<DropdownMenuItem<CategoryNotification>>(
                          (CategoryNotification masterCategory) {
                            return DropdownMenuItem<CategoryNotification>(
                              value: masterCategory,
                              child: Text(masterCategory.name),
                            );
                          },
                        ).toList(),
                        isExpanded: true,
                      ),
                      const SizedBox(height: 16),
                      const Text('Device collegato:'),
                      DropdownButtonFormField<String>(
                        value: deviceName,
                        onChanged: (String? newValue) {
                          setState(() {
                            deviceName = newValue;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Devices',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        items: deviceList
                            .map<DropdownMenuItem<String>>((String device) {
                          return DropdownMenuItem<String>(
                            value: device,
                            child: Text(
                              device,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        hint: const Text('Seleziona un device'),
                        isExpanded: true,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                // Controlli come prima
                String localNameTrim = localNameController.text.trim();
                String? selectedDeviceName = deviceName?.trim();

                if (localNameTrim.isEmpty ||
                    selectedDeviceName == null ||
                    selectedDeviceName.isEmpty) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Errore'),
                        content: const Text('Per favore compila tutti i campi'),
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

                bool categoryExists = customCategoryList.any(
                  (element) =>
                      element.name == localNameTrim &&
                      element.name != customCategoryList[index].name,
                );

                if (categoryExists) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Errore'),
                        content:
                            const Text('Categoria già presente nel sistema'),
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

                CategoryNotification newCategory = CategoryNotification(
                  name: localNameTrim,
                  device: selectedDeviceName!,
                  macroCategory: _selectedMasterCategory,
                );

                await DatabaseHelper.instance.updateCustomCategory(
                  customCategoryList[index].name,
                  newCategory.name,
                  newCategory.device,
                  newCategory.macroCategory,
                );

                _loadCategoryNotifications();
                Navigator.of(context).pop();
              },
              child: const Text('SALVA'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('ANNULLA'),
            ),
          ],
        );
      },
    );
  }


}