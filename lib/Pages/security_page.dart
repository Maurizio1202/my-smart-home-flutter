import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/page_titles.dart';
import 'package:flutter_application_1/Tools/video_viewer.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'dart:io';
import 'dart:math';
import 'package:video_player/video_player.dart';

import '../database/database_helper.dart';
import '../dataModel/securityEvent.dart';
import '../Tools/image_viewer.dart';
import '../Tools/add_securityEvent.dart';


class SecurityPage extends StatefulWidget {

  const SecurityPage({super.key});

  @override
  SecurityPageState createState() => SecurityPageState();
}

class SecurityPageState extends State<SecurityPage> {

  List<SecurityEvent> securityEventsList = [];
  bool _suitableDevices = false;
  bool _imageLoadingError = false;
  final List<String> _securityFootage = [
    'assets/securityVideos/securityFootage01.mp4',
    'assets/securityVideos/securityFootage02.mp4',
    'assets/securityVideos/securityFootage03.mp4',
    'assets/securityVideos/securityFootage04.mp4',
    'assets/securityVideos/securityFootage05.mp4',
    'assets/securityVideos/securityFootage06.mp4',
    'assets/securityVideos/securityFootage07.mp4',
    'assets/securityVideos/securityFootage08.mp4',
    'assets/securityVideos/securityFootage09.mp4',
    'assets/securityVideos/securityFootage10.mp4',
  ];
  String ?_randomVideo;
  late VideoPlayerController _controller;
  bool _cameras = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityEvents();
    _checkSuitableDevices();
    _initVideo();
    _checkCameras();
  }
  
  @override
  void deactivate() {
    _controller.play();
    super.deactivate();
  }

/*   @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  } */

  // Loads securityEvents from db
  Future<void> _loadSecurityEvents() async {
    securityEventsList = await DatabaseHelper.instance.getAllSecurityEvents();
    setState(() { });
  }

  //check for devices suitable to create a security event by calling checkForSecurityDevice()
  //returns true if there are devices suitable
  Future<void> _checkSuitableDevices() async {
    final dbHelper = DatabaseHelper.instance;
    _suitableDevices = await dbHelper.checkForSecurityDevice();
    setState(() {});
  }

  //Adds new securityEvent
  void _addSecurityEvent(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddSecurityEvent(),
      ),
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        // sync securityEvents register after pop
        _loadSecurityEvents();
        _initVideo();
      });
    });
  }  


  void _initVideo() {
    
    //select random video from list
    Random random = Random();
    int randomNumber1 = random.nextInt(10);
    _randomVideo = _securityFootage[randomNumber1];

    // Initialize the controller
    _controller = VideoPlayerController.asset(_randomVideo!);
    _controller.initialize().then((_) {
      setState(() {
        _controller.setLooping(true);
        _controller.play();
      });
    });
    
  }

  //checks for CCTVs
  Future<void> _checkCameras() async {
    final dbHelper = DatabaseHelper.instance;
    _cameras = await dbHelper.checkForCCTVs();
    setState(() {});
  }

  //Deletes a securityEvent 
  void _deleteSecurityEvent(int? id) async{
    if(id != null) {
      await DatabaseHelper.instance.deleteSecurityEventsByID(id);
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomHeadingTitle(titleText: 'Security'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //securityFootage
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30.0, horizontal: 13.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [ 
                    Text(
                      'Security Footage',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
            ),
            const SizedBox(height: 10),
            //if there are suitable devices show security Footage
            if(_cameras) 
            FutureBuilder(
              future: _controller.initialize(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0), 
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white, 
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              offset: const Offset(0, 4),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 9, 
                              child: VideoPlayer(_controller),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Row(
                                children: [
                                  const Row(
                                    children: [
                                      Text(
                                        'Live CCTV',
                                        style: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.radio_button_checked, color: Colors.red),
                                    ],
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.fullscreen),
                                    onPressed: () {
                                      if(_randomVideo != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => VideoViewer(videoPath: _randomVideo!),
                                          ),
                                        ).then((_) {
                                          // resume video 
                                          _controller.play();
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ),
                    ),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
            //otherwise display a warning
            if(! _cameras) 
            const Padding(
              padding: EdgeInsets.all(15.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [ 
                      Text(
                        'Non ci sono telecamere di sicurezza attive',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal, color: Colors.grey), 
                      )
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 40),
            const Divider(),
            // Security Event List
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [ 
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'Registro',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey[800],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'SecurityEvent dei dispositivi attivi',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal, color: Colors.grey), 
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            if( ! _suitableDevices)
            const Padding(
              padding: EdgeInsets.all(15.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [ 
                      Text(
                        'Non ci sono device di sicurezza attivi',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal, color: Colors.grey), 
                      )
                    ],
                  ),
                ),
              ),
            if(securityEventsList.isEmpty)
              const Padding(
                padding: EdgeInsets.all(15.0),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [ 
                        Text(
                          'Non ci sono SecurityEvent nel registro',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal, color: Colors.grey), 
                        )
                      ],
                    ),
                  ),
                ),
            if(securityEventsList.isNotEmpty)   
              SizedBox(
                height: (securityEventsList.length > 3) ? 400.0 : securityEventsList.length * 120.00,
                //width: 400,
                // List of securityEvents
                child: ListView.builder(
                shrinkWrap: true,
                itemCount: securityEventsList.length,
                itemBuilder: (context, index) {
                  // Sort list by chronological order
                  securityEventsList.sort((a, b) => b.time.compareTo(a.time));
                  // Current element
                  final securityEvent = securityEventsList[index];
                  if (securityEvent == null) {
                    // Return empty widget if element is null
                    return const SizedBox.shrink();
                  }
                  IconData leadingIcon;
                  if (securityEvent.category == 'Videocamera di Sorveglianza') {
                    leadingIcon = MdiIcons.cctv;
                  } else if (securityEvent.category == 'Sensore di Movimento') {
                    leadingIcon = MdiIcons.motionSensor;
                  } else {
                    // Default icon if device type is unknown
                    leadingIcon = Icons.device_unknown;
                  }
                  Widget trailingWidget;
                  if (securityEvent.multimedia != null) {
                    trailingWidget = GestureDetector(
                      onTap: () {
                        // Navigator to display image from multimedia
                        if (!_imageLoadingError) {
                          _imageLoadingError = false;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ImageView(imagePath: securityEvent.multimedia!),
                            ),
                          );
                        }
                      },
                      child: SizedBox(
                        // If multimedia belongs to file
                        child: securityEvent.multimedia!.startsWith('assets/Images/securityEvents/')
                            ? Image.asset(
                                securityEvent.multimedia!,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  // Show error icon if image is not loaded properly and setState
                                  setState(() {
                                    _imageLoadingError = true;
                                  });
                                  return const Padding(
                                    padding: EdgeInsets.only(right: 30.0),
                                    child: Icon(Icons.error),
                                  );
                                },
                              )
                            // Otherwise multimedia belongs to file
                            : Image.file(
                                File(securityEvent.multimedia!),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  // Show error icon if image is not loaded properly and setState
                                  setState(() {
                                    _imageLoadingError = true;
                                  });
                                  return const Padding(
                                    padding: EdgeInsets.only(right: 30.0),
                                    child: Icon(Icons.error),
                                  );
                                },
                              ),
                      ),
                    );
                  } else {
                    trailingWidget = const Padding(
                      padding: EdgeInsets.only(right: 30.0),
                      child: Icon(Icons.sensor_occupied),
                    );
                  }
                  // Wrap the ListTile with Dismissible
                  return Dismissible(
                    key: Key(securityEvent.id.toString()), // Use ID of the securityEvent
                    direction: DismissDirection.startToEnd, 
                    onDismissed: (direction) {
                      // Remove the item from the list
                      setState(() {
                        if(securityEvent.id != null) {
                          securityEventsList.removeAt(index);
                          _deleteSecurityEvent(securityEvent.id);
                        }
                      });
                      // Show a snackbar or perform any other action
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Record di ${securityEvent.device} eliminato')),
                      );
                    },
                    background: Container(
                      color: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerRight,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.0),
                        ),
                        shadowColor: Colors.grey.withOpacity(0.5),
                        child: ClipRRect(
                        borderRadius: BorderRadius.circular(25.0), 
                        child: Container(
                            color: Colors.white,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                              leading: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blueAccent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  leadingIcon,
                                  size: 25,
                                  color: Colors.blueAccent,
                                ),
                              ),
                              title: Text(
                                securityEvent.device,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    securityEvent.notification,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    securityEvent.time.toString().substring(0, 20),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black38,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: trailingWidget,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              ),
            const SizedBox(height: 30),
            Center(
              child: SizedBox(
                width: 125,  
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 255, 255, 255),  
                    foregroundColor: const Color.fromARGB(255, 0, 81, 255),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),  
                      side: const BorderSide(
                        color: Color.fromARGB(255, 38, 104, 248), // Colore del bordo
                        width: 2.0, // Larghezza del bordo
                      ),
                    ),
                    elevation: 5.0,  
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),  
                    child: Text(
                      'New',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onPressed: () {
                    _addSecurityEvent(context); 
                  }
                ),
              ),
            ),  
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}