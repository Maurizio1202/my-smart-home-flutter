class Automation{

  final String name;
  final String category;
  final String triggerEvent;
  final String action;
  final int predefined;
  int status;

  
  Automation({
    required this.name,
    required this.category,
    required this.triggerEvent,
    required this.action,
    required this.predefined,
    required this.status
  });

  void updateStatus(int newStatus) {
    status = newStatus;
  }


  Map<String, Object> toMap() {
    return {
      'name' : name,
      'category' : category,
      'triggerEvent' : triggerEvent,
      'action' : action,
      'predefined' : predefined,
      'status' : status,
    };
  }


  @override
  String toString(){
    return 'Automation{name: $name, category: $category, triggerEvent: $triggerEvent, action: $action, predefined: $predefined, status: $status}';
  }
}