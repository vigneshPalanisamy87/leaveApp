class Employee {
  final String id;
  final String type;

  Employee({required this.id, required this.type});

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      type: json['type']
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type
  };
}