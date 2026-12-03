import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/device_provider.dart';

class PieChartDetailPage extends StatefulWidget {
  final DeviceProvider deviceProvider;

  const PieChartDetailPage({super.key, required this.deviceProvider});

  @override
  PieChartDetailPageState createState() => PieChartDetailPageState();
}

class PieChartDetailPageState extends State<PieChartDetailPage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final energyData = _getEnergyConsumptionData();
    final keys = energyData.keys.toList();
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    if (energyData.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Dettaglio Consumi',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black,
              fontSize: 20.0,
            ),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            'Nessun device rilevato',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dettaglio Consumi',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black,
            fontSize: 20.0,
          ),
        ),
        centerTitle: true,
      ),
      body: isLandscape
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${keys[selectedIndex]}: ${energyData[keys[selectedIndex]]!.toStringAsFixed(1)} kWh',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: 4,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.4,
                            child: PieChart(
                              PieChartData(
                                sections: energyData.entries.map((entry) {
                                  int index = keys.indexOf(entry.key);
                                  return PieChartSectionData(
                                    value: entry.value,
                                    title: '',
                                    color: Colors.primaries[index % Colors.primaries.length],
                                    radius: selectedIndex == index ? 50 : 40,
                                  );
                                }).toList(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 50,
                                borderData: FlBorderData(show: false),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (keys.length > 1)
                        Flexible(
                          flex: 1,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: Theme.of(context).primaryColor,
                                inactiveTrackColor: Colors.grey,
                                trackHeight: 8.0,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 15.0),
                                overlayShape: const RoundSliderOverlayShape(overlayRadius: 30.0),
                              ),
                              child: Slider(
                                value: selectedIndex.toDouble(),
                                min: 0,
                                max: (keys.length - 1).toDouble(),
                                divisions: keys.length - 1,
                                onChanged: (double value) {
                                  setState(() {
                                    selectedIndex = value.toInt();
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${keys[selectedIndex]}: ${energyData[keys[selectedIndex]]!.toStringAsFixed(1)} kWh',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: 4,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: PieChart(
                              PieChartData(
                                sections: energyData.entries.map((entry) {
                                  int index = keys.indexOf(entry.key);
                                  return PieChartSectionData(
                                    value: entry.value,
                                    title: '',
                                    color: Colors.primaries[index % Colors.primaries.length],
                                    radius: selectedIndex == index ? 70 : 60,
                                  );
                                }).toList(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 70,
                                borderData: FlBorderData(show: false),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (keys.length > 1)
                        Flexible(
                          flex: 1,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: Theme.of(context).primaryColor,
                                inactiveTrackColor: Colors.grey,
                                trackHeight: 8.0,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 15.0),
                                overlayShape: const RoundSliderOverlayShape(overlayRadius: 30.0),
                              ),
                              child: Slider(
                                value: selectedIndex.toDouble(),
                                min: 0,
                                max: (keys.length - 1).toDouble(),
                                divisions: keys.length - 1,
                                onChanged: (double value) {
                                  setState(() {
                                    selectedIndex = value.toInt();
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Map<String, double> _getEnergyConsumptionData() {
    return widget.deviceProvider.consume;
  }
}
