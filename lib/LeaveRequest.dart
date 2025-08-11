//import 'dart:ffi';

class LeaveRequest {
  String type;
  String status;
  DateTime date;
  double totalDays;

  LeaveRequest({
    required this.type,
    required this.status,
    required this.date,
    required this.totalDays,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      type: json['type'],
      status: json['status'],
      date: json['date'].toDate(),
      totalDays: json['totalDays'],
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'status': status,
    'date': date,
    'totalDays': totalDays,
  };
}