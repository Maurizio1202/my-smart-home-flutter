import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import 'package:flutter_application_1/Tools/pie_chart_detail_page.dart';
import 'package:provider/provider.dart';
import '../../dataModel/device.dart';
import '../../Tools/device_provider.dart';

class EnergyPage extends StatefulWidget {
  const EnergyPage({super.key});

  @override
  EnergyPageState createState() => EnergyPageState();
}

class EnergyPageState extends State<EnergyPage> {
  @override
  Widget build(BuildContext context) {
    final deviceProvider = Provider.of<DeviceProvider>(context);
    final totalConsumption =
        deviceProvider.consume.values.fold(0.0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Energy Report'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildPieChartCard(context, deviceProvider, totalConsumption),
          ...deviceProvider.devices.map((device) {
            return Card(
              elevation: 4,
              color: Colors.white,
              margin: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25.0),
                child: Container(
                  color: Colors.white,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16.0),
                    leading: Icon(
                      _getDeviceIcon(device),
                      color: _getDeviceIconColor(device),
                    ),
                    title: Text(
                      device.name!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Categoria: ${device.category}\nClasse Energetica: ${device.energyClass}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: Text(
                      'Status: ${device.status}',
                      style: TextStyle(
                        color: _getDeviceIconColor(device),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      _showDeviceDetailsDialog(context, deviceProvider,
                          deviceProvider.devices.indexOf(device));
                    },
                  ),
                ),
              ),
            );
          })
        ],
      ),
    );
  }

  Widget _buildPieChartCard(
      BuildContext context, DeviceProvider deviceProvider, double totalConsumption) {
    return Card(
      color: Colors.white, 
      margin: const EdgeInsets.all(16.0),
      elevation: 4.0,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  PieChartDetailPage(deviceProvider: deviceProvider),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildPieChart(context, deviceProvider),
              const SizedBox(height: 10),
              Text(
                'Consumo totale: ${totalConsumption.toStringAsFixed(1)} kWh',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(BuildContext context, DeviceProvider deviceProvider) {
    final energyData = _getEnergyConsumptionData(deviceProvider);

    if (energyData.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'Nessun device rilevato',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: energyData.entries.map((entry) {
            return PieChartSectionData(
              value: entry.value,
              title: '',
              color: Colors.primaries[
                  energyData.keys.toList().indexOf(entry.key) %
                      Colors.primaries.length],
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Map<String, double> _getEnergyConsumptionData(DeviceProvider deviceProvider) {
    return deviceProvider.consume;
  }

  IconData _getDeviceIcon(Device device) {
    switch (device.category) {
      case 'Porta':
      case 'Luci':
      case 'Videocamera':
        return device.status!.contains('Accesa') ||
                device.status!.contains('Acceso')
            ? Icons.check_circle
            : Icons.error;
      default:
        return device.status!.contains('Acceso') ||
                device.status!.contains('Accesa')
            ? Icons.check_circle
            : Icons.error;
    }
  }

  Color _getDeviceIconColor(Device device) {
    return device.status!.contains('Acceso') || device.status!.contains('Accesa')
        ? Colors.green
        : Colors.red;
  }

  void _showDeviceDetailsDialog(
    BuildContext context, DeviceProvider deviceProvider, int index) {
  final device = deviceProvider.devices[index];

  showDialog(
  context: context,
  builder: (_) => AlertDialog(
    backgroundColor: Colors.white, 
    title: Center(
      child: Text(
        '${device.name}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Suggerimento:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            getEnergySavingTips(device),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
                  ElevatedButton(
                    onPressed: () {
                      if (deviceProvider.isTimerActiveForDevice(index)) {
                        _showCancelTimerDialog(context, deviceProvider, index);
                      } else {
                        _showTimerDialog(context, deviceProvider, index);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.blue, // Colore di sfondo del pulsante
                      foregroundColor:
                          Colors.white, // Colore del testo nel pulsante
                    ),
                    child: Text(
                      deviceProvider.isTimerActiveForDevice(index)
                          ? 'Cancella Timer'
                          : 'Imposta Timer',
                    ),
                  ),

            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () {
          Navigator.of(context).pop();
        },
        child: const Text('Chiudi'),
      ),
    ],
  ),
);

}

  String getEnergySavingTips(Device device) {
    switch (device.category) {
      case 'Porta':
        return 'Assicurati di chiudere le porte quando non sono necessarie per evitare dispersioni di calore.';
      case 'Allarme':
        return 'Se lo ritieni opportuno, metti l\'allarme in stand-by se sei in casa.';
      case 'Luci':
        return 'Spegni le luci quando non sono necessarie e considera l\'uso di lampadine a basso consumo energetico.';
      case 'Termostato':
        return 'Imposta il termostato a una temperatura moderata per ridurre il consumo energetico.';
      case 'Televisore':
        return 'Spegni il televisore quando non è in uso e utilizza modalità a basso consumo energetico se disponibili.';
      case 'Frigorifero':
        return 'Mantieni il frigorifero a una temperatura moderata e non lasciare la porta aperta troppo a lungo.';
      case 'Videocamera di Sorveglianza':
        return 'Spegni la videocamera di sicurezza quando non è necessaria, o usa modalità di rilevamento del movimento.';
      case 'Sensore di Movimento':
        return 'Posiziona i sensori in luoghi strategici e non in aree di alto traffico o esposizione, che potrebbero causare falsi allarmi.';
      default:
        return 'Ottimizza l\'uso di questo dispositivo per ridurre il consumo energetico.';
    }
  }

  void _showCancelTimerDialog(
    BuildContext context, DeviceProvider deviceProvider, int index) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white, 
        title: Text(
          'Annulla Timer per ${deviceProvider.devices[index].name}',
          style: const TextStyle(
            fontWeight: FontWeight.bold, 
          ),
        ),
        content: const Text('Sei sicuro di voler annullare il timer?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Indietro'),
          ),
          TextButton(
            onPressed: () {
              deviceProvider.cancelTimerForDevice(index);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Timer annullato per ${deviceProvider.devices[index].name}.'),
                  duration: const Duration(seconds: 3),
                ),
              );
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue,
            ),
            child: const Text('Conferma'),
          ),
        ],
      );
    },
  );
}


  void _showTimerDialog(
    BuildContext context, DeviceProvider deviceProvider, int index) {
  final hourController = TextEditingController();
  final minuteController = TextEditingController();
  final secondController = TextEditingController();

  final device = deviceProvider.devices[index];
  final isDeviceOn =
      device.status!.contains('Acceso') || device.status!.contains('Accesa');
  final action = isDeviceOn ? 'spegnere' : 'accendere';

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white, 
        title: Text(
          'Imposta il timer per $action il dispositivo',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          softWrap: true,
        ),
        content: SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: hourController,
                  decoration: const InputDecoration(
                    labelText: 'Ore (0-99)',
                    counterText: '',
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                ),
                TextField(
                  controller: minuteController,
                  decoration: const InputDecoration(
                    labelText: 'Minuti (0-59)',
                    counterText: '',
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                ),
                TextField(
                  controller: secondController,
                  decoration: const InputDecoration(
                    labelText: 'Secondi (0-59)',
                    counterText: '',
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () {
              final hours = int.tryParse(hourController.text) ?? 0;
              final minutes = int.tryParse(minuteController.text) ?? 0;
              final seconds = int.tryParse(secondController.text) ?? 0;

              if (hours < 0 ||
                  hours > 99 ||
                  minutes < 0 ||
                  minutes > 59 ||
                  seconds < 0 ||
                  seconds > 59) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Per favore, inserisci valori validi: Ore (0-99), Minuti (0-59), Secondi (0-59).'),
                    duration: Duration(seconds: 3),
                  ),
                );
                return;
              }

              final totalSeconds = hours * 3600 + minutes * 60 + seconds;
              if (totalSeconds > 0) {
                deviceProvider.setTimerForDevice(index, totalSeconds);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Timer di $hours ore, $minutes minuti e $seconds secondi impostato per ${device.name}.'),
                    duration: const Duration(seconds: 3),
                  ),
                );

                Navigator.of(context).pop();
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue,
            ),
            child: const Text('Imposta'),
          ),
        ],
      );
    },
  );
}


}
