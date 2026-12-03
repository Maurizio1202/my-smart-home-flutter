class AppNotification {
  final int? id;
  final String text;
  final String categoryNotify;
  final String categoryDevice;
  final DateTime time;
  final String device;

  AppNotification({
    this.id,
    required this.text,
    required this.categoryNotify,
    required this.categoryDevice,
    required this.time,
    required this.device,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device': device,
      'categoryNotify': categoryNotify,
      'categoryDevice': categoryDevice,
      'text': text,
      'time': time.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'AppNotification{id: $id, text: $text, categoryNotify: $categoryNotify, categoryDevice: $categoryDevice, time: $time, device: $device}';
  }
}
