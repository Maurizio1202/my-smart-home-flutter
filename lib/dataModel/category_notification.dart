class CategoryNotification {
  final int? id;
  final String name;
  String device;
  final String macroCategory;

  CategoryNotification({
    this.id,
    required this.name,
    required this.device,
    required this.macroCategory,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'device': device,
      'macroCategory': macroCategory,
    };
  }

  @override
  String toString() {
    return 'CategoryNotification{id: $id, name: $name, device: $device, macroCategory: $macroCategory}';
  }
}
