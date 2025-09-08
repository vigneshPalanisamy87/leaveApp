import 'package:flutter/foundation.dart';
import 'package:leave_app/LeaveBalance.dart';
import 'package:leave_app/LeaveRequest.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<LeaveBalance> _leaveBalances = [];
  List<LeaveRequest> _leaveRequests = [];

  List<LeaveBalance> get leaveBalances => _leaveBalances;
  List<LeaveRequest> get leaveRequests => _leaveRequests;

  List<LeaveBalance> _defaultleaveBalances = [
    LeaveBalance(type: 'Annual Leave', days: 14.0),
    LeaveBalance(type: 'Medical Leave', days: 14.0),
    LeaveBalance(type: 'Floating Holiday', days: 2.0),
  ];

  Future<void> defaultData() async {
    final balanceSnapshot = await _db.collection('leaveBalances').get();
    if (balanceSnapshot.size == 0) {
      for (LeaveBalance leaveBalance in _defaultleaveBalances) {
        await _db.collection('leaveBalances').add(leaveBalance.toJson());
        _leaveBalances.add(leaveBalance);
      }
    }
    fetchData();
  }

  Future<void> fetchData() async {
    // Fetch leave balances
    final balanceSnapshot = await _db.collection('leaveBalances').get();
    _leaveBalances = balanceSnapshot.docs.map((doc) {
      return LeaveBalance.fromJson(doc.data());
    }).toList();

    // Fetch leave requests
    final requestSnapshot = await _db.collection('leaveRequests').get();
    _leaveRequests = requestSnapshot.docs.map((doc) {
      return LeaveRequest.fromJson(doc.data());
    }).toList();

    notifyListeners();
  }

  Future<void> addLeaveRequest(LeaveRequest request) async {
    await _db.collection('leaveRequests').add(request.toJson());
    _leaveRequests.add(request);
    notifyListeners();
  }

  Future<void> updateBalance(String type, double newDays) async {
    final query = await _db
        .collection('leaveBalances')
        .where('type', isEqualTo: type)
        .get();

    if (query.docs.isNotEmpty) {
      LeaveBalance leaveBalance = LeaveBalance.fromJson( query.docs.first.data());
      double days = leaveBalance.days - newDays;
      await query.docs.first.reference.update({'days': days});
    } else {
      await _db.collection('leaveBalances').add({
        'type': type,
        'days': newDays,
      });
    }

    await fetchData(); // Refresh from DB
  }
}


