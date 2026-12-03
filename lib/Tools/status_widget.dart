import 'package:flutter/material.dart';
import 'utils.dart';

class Statuswidget {
  //Variabili di selezione per lo stato
  String selectedStatusDoor = '';
  String selectedStatusLight = '';
  String selectedStatusTerm = '';
  double selectedTemp = 20.0;  // Per Termostato
  String selectedStatusFreez = '';
  double selectedTempFreez = 2.0; 
  String selectedStatusTV = '';
  String selectedStatusCamera = '';
  String selectedStatusMoove = '';
  String selectedStatusAlarm = '';

  //Variabili di selezione per l'energia 
  String selectedEnery = '';

  bool showErrorName = false;
  bool showErrorNameCategory = false;
  bool showErrorType = false;
  bool showErrorStatus = false;
  bool showErrorEnergy = false;
  
  // Status Porta
  Widget statusPorta(StateSetter setState) {
    return Wrap(
      children: [
        const Text('Selezionare lo status attuale della porta: '),
        buildRadioOption('Aperta', selectedStatusDoor, (value) {
          setState(() {
            selectedStatusDoor = value!;
          });
        }),
        buildRadioOption('Chiusa', selectedStatusDoor, (value) {
          setState(() {
            selectedStatusDoor = value!;
          });
        }),
        ErrorMessageStatus(),
      ],
    );
  }

  // Status Luci
  Widget statusLuci(StateSetter setState) {
    return Wrap(
      children: [
        Text('Selezionare lo status attuale delle Luci: '),
        buildRadioOption('Accese', selectedStatusLight, (value) {
          setState(() {
            selectedStatusLight = value!;
          });
        }),
        buildRadioOption('Spente', selectedStatusLight, (value) {
          setState(() {
            selectedStatusLight = (value!);
          });
        }),
        ErrorMessageStatus(),
        
      ],
    );
  }

  // Status Termostato
  Widget statusTermostato(StateSetter setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selezionare lo status attuale del termostato: '),
        buildRadioOption('Acceso', selectedStatusTerm, (value) {
          setState(() {
            selectedStatusTerm = (value!);
          });
        }),
        buildRadioOption('Spento', selectedStatusTerm, (value) {
          setState(() {
            selectedStatusTerm = (value!);
          });
        }),
        ErrorMessageStatus(),
        if(selectedStatusTerm=='Acceso') bindSlider(setState),
      ],
      
    );
  }

  // Status Frigorifero
  Widget statusFrigo(StateSetter setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selezionare lo status attuale del frigorifero: '),
        buildRadioOption('Acceso', selectedStatusFreez, (value) {
          setState(() {
            selectedStatusFreez = (value!);
          });
        }),
        buildRadioOption('Spento', selectedStatusFreez, (value) {
          setState(() {
            selectedStatusFreez = (value!);
          });
        }),
        ErrorMessageStatus(),
        if(selectedStatusFreez=='Acceso') bindSliderFreez(setState)
      ],
    );
  }

  // Status TV
  Widget statusTelevisore(StateSetter setState) {
    return Wrap(
      children: [
        Text('Selezionare lo status attuale della TV: '),
        buildRadioOption('Accesa', selectedStatusTV, (value) {
          setState(() {
            selectedStatusTV = (value!);
          });
        }),
        buildRadioOption('Spenta', selectedStatusTV, (value) {
          setState(() {
            selectedStatusTV = (value!);
          });
        }),
        ErrorMessageStatus(),
      ],
    );
  }

  // Status Camera
  Widget statusCamera(StateSetter setState) {
    return Wrap(
      children: [
        Text('Selezionare lo status attuale della VideoCamera: '),
        buildRadioOption('Accesa', selectedStatusCamera, (value) {
          setState(() {
            selectedStatusCamera = (value!);
          });
        }),
        buildRadioOption('Spenta', selectedStatusCamera, (value) {
          setState(() {
            selectedStatusCamera = (value!);
          });
        }),
        ErrorMessageStatus(),
      ],
    );
  }
  Widget statusMooveSensor(StateSetter setState) {
    return Wrap(
      children: [
        Text('Selezionare lo status attuale del sensore di movimento: '),
        buildRadioOption('Acceso', selectedStatusMoove, (value) {
          setState(() {
            selectedStatusMoove = (value!);
          });
        }),
        buildRadioOption('Spento', selectedStatusMoove, (value) {
          setState(() {
            selectedStatusMoove = (value!);
          });
        }),
        ErrorMessageStatus(),
      ],
    );
  }
  Widget statusAlarm(StateSetter setState) {
    return Wrap(
      children: [
        const Text('Selezionare lo status attuale dell\'Allarme: '),
        buildRadioOption('Acceso', selectedStatusAlarm, (value) {
          setState(() {
            selectedStatusAlarm = (value!);
          });
        }),
        buildRadioOption('Spento', selectedStatusAlarm, (value) {
          setState(() {
            selectedStatusAlarm = (value!);
          });
        }),
        ErrorMessageStatus(),
      ],
    );
  }
  
  Widget selectionEnergy(StateSetter setState) {
    return Wrap(
      children: [
        Text('Selezionare la classe energetica del dispositivo: '),
        buildRadioOption('A++', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('A+', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('A', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('B', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('C', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('D', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('E', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('F', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        buildRadioOption('G', selectedEnery, (value) {
          setState(() {
            selectedEnery = value!;
          });
        }),
        ErrorMessageEnergy()
      ],
    );
  }
  
  Widget bindSlider(StateSetter setState) {
    return Column(
      children: [Text('Selezionare la temperatura attuale del Termostato:'),
        Slider(
          min: 0,
          max: 30,
          value: selectedTemp,
          label: selectedTemp.toString(),
          onChanged: (value) {
            setState(() {
              selectedTemp = value;
            });
          },
        ),
        Text(
          'Temperatura selezionata: ${selectedTemp.toStringAsFixed(2)} °C',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        ],
    );
  }
  
  Widget bindSliderFreez(StateSetter setState) {
    return Column(
      children: [
        Text('Selezionare la temperatura attuale del Frigorifero:'),
        Slider(
          min: 2,
          max: 8,
          value: selectedTempFreez,
          label: selectedTempFreez.toString(),
          onChanged: (value) {
            setState(() {
              selectedTempFreez = value;
            });
          },
        ),
        Text(
          'Temperatura selezionata: ${selectedTempFreez.toStringAsFixed(2)} °C',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        ],
    );
  }

  

  Widget ErrorMessageName() {
    return Visibility(
      visible: showErrorName,
      child: Text(
        'Per favore indica il nome del dispositivo',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.red
        ),
      ),
    );
  }
  Widget ErrorMessageNameCategory() {
    return Visibility(
      visible: showErrorNameCategory,
      child: const Text(
        'Per favore indica il nome della nuova categoria',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.red
        ),
      ),
    );
  }

  Widget ErrorMessageType() {
    return Visibility(
      visible: showErrorType,
      child: Text(
        'Per favore seleziona la tipologia del dispositivo',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.red
        ),
      ),
    );
  }

  Widget ErrorMessageStatus() {
    return Visibility(
      visible: showErrorStatus,
      child: Text(
        'Per favore seleziona lo status del dispositivo',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.red
        ),
      ),
    );
  }

  Widget ErrorMessageEnergy() {
    return Visibility(
      visible: showErrorEnergy,
      child: Text(
        'Per favore seleziona la classe enegetica del dispositivo',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.red
        ),
      ),
    );
  }
  

}


