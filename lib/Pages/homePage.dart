import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import 'package:flutter_application_1/Tools/utils.dart';
import 'package:provider/provider.dart';
import '../../Tools/device_provider.dart';
import '../../dataModel/device.dart';
import '../Tools/add_categorynotify.dart';
import '../dataModel/app_notification.dart';
import '../database/database_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  late DeviceProvider deviceProvider;
  List<AppNotification> notificationList = [];
  
  @override
  void initState() {
    super.initState();
    _initializeData();
    _loadNotifications();
  }

  Future<void> _initializeData() async {
    deviceProvider = Provider.of<DeviceProvider>(context, listen: false);
    await deviceProvider.loadDevicesFromDatabase(); 
    setState(() {}); 
  }

  Future<void> _loadNotifications() async {
    notificationList = await DatabaseHelper.instance.getAllNotification();
    notificationList.sort((a, b) => b.time.compareTo(a.time));
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    deviceProvider = Provider.of<DeviceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Dashboard')
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildSectionTitle('Status dei tuoi device preferiti:'),
            _buildDeviceStatusList(),
            const SizedBox(height: 50),
            _buildSectionTitle('Notifiche recenti:'),
            _buildNotificationList(),
            const SizedBox(height: 50),
            _builNewNotificationCategory(),
            const SizedBox(height: 50),
            _buildSectionTitle('Controllo rapido dei dispositivi:'),
            _buildDeviceControlList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.blueGrey[800],
        ),
      ),
    );
  }

  Widget _buildDeviceStatusList() {
    final devices = deviceProvider.devices.where((device) => device.isPrimary == 1).toList();
    final devicesToShow = devices.length > 3 ? devices.sublist(0, 3) : devices;
    if(devices.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 60.0, bottom: 60.0), 
          child: Text(
            'Aggiungi device preferiti dalla pagina dei device',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }
    return Column(
      children: List.generate(
        devicesToShow.length,
        (index) {
          final device = devicesToShow[index];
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
                  leading: Icon(
                    device.status == 'Acceso' ? Icons.check_circle : Icons.error,
                    color: device.status == 'Acceso' ? Colors.green : Colors.red,
                  ),
                  title: Text(device.name!),
                  subtitle: Text('Status: ${device.status}, Categoria: ${device.category}'),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationList() {
    _loadNotifications();
    return Column(
      children: List.generate(
        notificationList.length > 4 ? 4 : notificationList.length,
        (index) {
          final notification = notificationList[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25.0),
            ),
            elevation: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25.0), 
              child: Container(
                color: Colors.white,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  leading: Icon(
                  Icons.notification_important,
                    color: _getNotificationColor(notification.categoryNotify),
                  ),
                  title: Text('Categoria: ${notification.categoryNotify}'),
                  subtitle: _showInfo(notification),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceControlList() {
    if(deviceProvider.devices.isEmpty){
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 30.0), 
          child: Text(
            'Aggiungi device dalla pagina dei device',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.black,
            ),
          ),
        ),
      );
    }
    return Column(
      children: List.generate(
        deviceProvider.devices.length > 5 ? 5 : deviceProvider.devices.length,
        (index) {
          final device = deviceProvider.devices[index];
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
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  leading: Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: device.status == 'Acceso' ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Icon(
                      device.status == 'Acceso' ? Icons.check_circle : Icons.error,
                      color: device.status == 'Acceso' ? Colors.green : Colors.red,
                      size: 30.0,
                    ),
                  ),
                  title: Text(
                    device.name!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.0,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14.0,
                      ),
                      children: [
                        const TextSpan(
                          text: 'Status: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: device.status,
                        ),
                        const TextSpan(
                          text: '\nCategoria: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: device.category,
                        ),
                      ],
                    ),
                  ),
                  trailing: Switch(
                    activeColor: Colors.blueAccent,
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: Colors.grey[300],
                    value: device.status == 'Acceso',
                    onChanged: (bool newValue) {
                      String newStatus = newValue ? 'Acceso' : 'Spento';
                      deviceProvider.setDeviceStatus(index, newStatus);
                      Device newD = Device(
                        name: device.name!,
                        status: mapUserStatusToSystemStatus(newStatus),
                        category: device.category!,
                        energyClass: device.energyClass!,
                        temperature: device.temperature,
                        isPrimary: device.isPrimary,
                      );
                      deviceProvider.updateDevice(index, newD);
                      deviceProvider.createNotification(newD);
                      _loadNotifications();
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _showInfo(AppNotification notification) {

    String formattedDate = notification.time.toString().substring(0, 19);
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Data: ',
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.bold, 
            ),
          ),
          TextSpan(
            text: '$formattedDate\n', 
            style: TextStyle(color: Colors.grey[700]),
          ),
          TextSpan(
            text: 'Device: ',
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.bold, 
            ),
          ),
          TextSpan(
            text: '${notification.device}\n',
            style: TextStyle(color: Colors.grey[700]),
          ),
          TextSpan(
            text: 'Messaggio: ',
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.bold, 
            ),
          ),
          TextSpan(
            text: notification.text, 
            style: TextStyle(color: Colors.grey[700]),
          ),
        ],
      ),
    );

  }

  Color _getNotificationColor(String category) {
    switch (category) {
      case 'Spegnimento':
        return Colors.red;
      case 'Inserimento':
        return Colors.blue;
      case 'Accensione':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  Widget _builNewNotificationCategory() {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.blueAccent, backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.blueAccent, width: 2.0),
          ),
          elevation: 3.0,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        ),
        child: const Text(
          'Gestisci le tue categorie',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: () {
          _addNewCategoryNotify(context);
        },
      ),
    );
  }

  void _addNewCategoryNotify(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCategoryNotify(),
      ),
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        _loadNotifications();
      });
    });
  }
}
