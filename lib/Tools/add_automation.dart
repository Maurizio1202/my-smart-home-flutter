import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../dataModel/automation.dart';

class AddAutomationForm extends StatefulWidget {
  final String? name;
  final String? category;
  final String? triggerEvent;
  final String? action;
  final bool noParameters;

  const AddAutomationForm({
    super.key, 
    this.name,
    this.category, 
    this.triggerEvent, 
    this.action,
    required this.noParameters
  });

  @override
  AddAutomationFormState createState() => AddAutomationFormState();
}

class AddAutomationFormState extends State<AddAutomationForm> {
  List<String> categories = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _category;
  String? _name;
  String? _triggerEvent;
  String? _action;
  int _status = 0; // 0: not active, 1: active

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Caricamento dei dati dal database
  Future<void> loadData() async { 
    categories = await DatabaseHelper.instance.getCategories();
    setState(() {});
  }

  // Add the automation to the db
  Future<void> addNewAutomation() async {
    Automation automation = Automation(
      name: _name!,
      category: _category!,
      triggerEvent: _triggerEvent!,
      action: _action!,
      predefined: 0,
      status: _status,
    );
    await DatabaseHelper.instance.insertAutomation(automation);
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
          'Nuova Automazione',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        //if there are no devices don't display form to add Automation
        child: categories.isEmpty? 
        Center(
          child: Card(
            color: Colors.white,
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(25.0),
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
                          image: AssetImage('assets/Images/AddAutomation/automationImage1.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Non sono presenti device per cui creare Automazioni.",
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
                            image: AssetImage('assets/Images/AddAutomation/automationImage1.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Crea la tua Automazione!",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Inserisci i parametri dell'Automazione.",
                          textAlign: TextAlign.center,
                        ),
                      ),
                      //if the categories copied as parameters is not available display a warning message
                      if (! categories.contains(widget.category) && ! widget.noParameters ) 
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            "La categoria selezionata non è presente tra i device disponibili",
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: categories.contains(widget.category) ?  widget.category: null,
                        onChanged: (String? newValue) {
                          setState(() {
                            _category = newValue;
                          });
                        },
                        onSaved: (String? newValue) {
                          _category = newValue;
                        },
                        decoration: InputDecoration(
                          labelText: 'Categoria',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        dropdownColor: Colors.white,
                        items: categories.map<DropdownMenuItem<String>>((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        hint: const Text('Seleziona una categoria'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Seleziona una categoria';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: widget.name,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Inserisci il nome';
                          }
                          if (value.length > 17) {
                            return 'Nome troppo lungo';
                          }
                          return null;
                        },
                        onSaved: (value) => _name = value,
                        decoration: InputDecoration(
                          labelText: 'Nome',
                          hintText: 'Inserisci il nome',
                          prefixIcon: const Icon(Icons.border_color),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: widget.triggerEvent,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Aggiungi un Trigger Event';
                          }
                          if (value.length > 27) {
                            return 'Descrizione troppo lunga';
                          }
                          return null;
                        },
                        onSaved: (value) => _triggerEvent = value,
                        decoration: InputDecoration(
                          labelText: 'Trigger Event',
                          hintText: 'Specifica l\'Evento Trigger',
                          prefixIcon: const Icon(Icons.event),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: widget.action,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Aggiungi un\'Azione';
                          }
                          if (value.length > 25) {
                            return 'Descrizione troppo lunga';
                          }
                          return null;
                        },
                        onSaved: (value) => _action = value,
                        decoration: InputDecoration(
                          labelText: 'Action',
                          hintText: 'Specifica l\'Azione',
                          prefixIcon: const Icon(Icons.play_arrow),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.check_circle,
                                  color: _status == 1 ? Colors.green : Colors.grey,
                                  size: 30.0,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _status = 1;
                                  });
                                },
                              ),
                              const Text('Attiva'),
                            ],
                          ),
                          Column(
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.cancel,
                                  color: _status == 0 ? Colors.red : Colors.grey,
                                  size: 30.0,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _status = 0;
                                  });
                                },
                              ),
                              const Text('Non Attiva'),
                            ],
                          ),
                        ],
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
                              'Crea Automazione',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              _formKey.currentState?.save();
                              addNewAutomation();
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