class SecurityEvent{

  final int? id;
  final String device;
  final String category;
  final String notification;
  final DateTime time;
  final String? multimedia;

  SecurityEvent({
    this.id,
    required this.device,
    required this.category,
    required this.notification,
    required this.time,
    this.multimedia,
  });

  Map<String, Object?> toMap(){
    return{
      'id' : id,
      'device' : device,
      'category' :category,
      'notification' : notification,
      'time' : time,
      'multimedia' : multimedia!,
    };
  }

  @override
  String toString() {
    return 'SecurityEvent{id: $id, device: $device, category: $category, notification: $notification, time: $time, multimedia: $multimedia}';
  }
}