import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Tools/dashboard.dart';
import 'package:flutter_application_1/main.dart';

class FirebaseApi {
  //create instance of firebase messaging
  final _firebaseMessaging = FirebaseMessaging.instance;

  //init notification
  Future<void> initNotifications() async {
    //request permission from user 
    await _firebaseMessaging.requestPermission();

    //fetch the FCM token for device
     final fCMToken = await _firebaseMessaging.getToken();
    print('TOKEN' );
    print(fCMToken); 

    //init further settings for push notifications
    initPushNotifications();
  }

  //handle the received messages
  void handleMessage(RemoteMessage? message) {
    int pageIndex;
    //if the message is null return
    if(message == null) {
      return;
    } 
    //otherwise navigate to the page
    Map<String, dynamic> data = message.data;
    String? category = data['category'];

    switch (category) {
      case 'home':
        pageIndex = 0; //homepage index
        break;
      case 'device':
        pageIndex = 1; //device_page index
        break;
      case 'security':
        pageIndex = 2; //security_page index
        break;
      case 'energy':
        pageIndex = 3; //energy_page index
        break;
      case 'automation':
        pageIndex = 4; //automation_page index
        break;
      default:
        pageIndex = 0; //homepage index
        break;
  }

    navigatorKey.currentState?.pushReplacement(
    MaterialPageRoute(
      builder: (context) => DashBoard(initialIndex: pageIndex),
    ),
  );

  }

  //init foreground and background settings
  Future initPushNotifications() async {
    //handle notification if the app is terminated and opens again
    FirebaseMessaging.instance.getInitialMessage().then(handleMessage);

    //attach event listner for opening notification in the app
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
  }

}