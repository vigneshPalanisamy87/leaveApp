class LeaveBalance {
  final String type;
  final double days;

  LeaveBalance({required this.type, required this.days});

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      type: json['type'],
      days: (json['days'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'days': days,
  };
}
