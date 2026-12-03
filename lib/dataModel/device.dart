

class Device{

  String? name;
  String? category;
  double? temperature;              // ? permette valori null
  String? status;
  String? energyClass;
  int? isPrimary; 


  Device({
    this.name,
    this.category,
    this.temperature,               // Campo non obbligatorioR
    this.status,
    this.energyClass,
    this.isPrimary,
  });


  void updateTemperature(double? newTemperature) {
    temperature = newTemperature;
  }


  
  Map<String, Object> toMap() {
  return {
    'name': name!,
    'category': category!,
    'temperature': temperature ?? 0.0,
    'status': status!,
    'energyClass': energyClass!,
    'isPrimary': isPrimary ?? 0,
  };
}


  @override
  String toString(){
    return 'Device{name: $name, category: $category, temperature: $temperature, status: $status, energyClass: $energyClass, isPrimary: $isPrimary}';
  }
}




  