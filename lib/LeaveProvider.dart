import 'dart:ffi';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:leave_app/LeaveBalance.dart';
import 'package:leave_app/LeaveRequest.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:leave_app/employee.dart';

class LeaveProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Employee? _employee;
  bool leaveBalanceCreated = false;

  List<LeaveBalance> _leaveBalances = [];
  List<LeaveRequest> _leaveRequests = [];

  List<LeaveBalance> get leaveBalances => _leaveBalances;
  List<LeaveRequest> get leaveRequests => _leaveRequests;

  List<LeaveBalance> _defaultleaveBalances = [
    LeaveBalance(type: 'Annual Leave', days: 14.0),
    LeaveBalance(type: 'Medical Leave', days: 14.0),
    LeaveBalance(type: 'Floating Holiday', days: 2.0),
  ];

  void setUser(User? user) {
    if (user != null) {
       _employee = Employee(id: user.uid,  type: "emmployee");
        final employees = _db.collection('users');
        employees.doc(user.uid).set(_employee!.toJson());
        defaultData();
    }
  }

  Future<void> defaultData() async {
    if (_employee == null || leaveBalanceCreated) return;
    leaveBalanceCreated = true;
    final employeeId = _employee!.id;
    final balanceSnapshot = await _db.collection('users/$employeeId/leaveBalances').get();
    if (balanceSnapshot.docs.isEmpty) {
      for (LeaveBalance leaveBalance in _defaultleaveBalances) {
        await _db.collection('users/$employeeId/leaveBalances').add(leaveBalance.toJson());
      }
    }
    fetchData();
  }

  Future<void> fetchData() async {
    // Fetch leave balances
    if (_employee == null) return;

    final uid = _employee!.id;

    final balanceSnapshot = await _db.collection('users/$uid/leaveBalances').get();
    _leaveBalances = balanceSnapshot.docs.map((doc) {
      return LeaveBalance.fromJson(doc.data());
    }).toList();

    // Fetch leave requests
    final requestSnapshot = await _db.collection('users/$uid/leaveRequests').get();
    _leaveRequests = requestSnapshot.docs.map((doc) {
      return LeaveRequest.fromJson(doc.data());
    }).toList();

    notifyListeners();
  }

  Future<void> addLeaveRequest(LeaveRequest request) async {
    if (_employee == null) return;

    final uid = _employee!.id;
    await _db.collection('users/$uid/leaveRequests').add(request.toJson());
    _leaveRequests.add(request);
    notifyListeners();
  }

  Future<void> updateBalance(String type, double newDays) async {
    if (_employee == null) return;

    final uid = _employee!.id;
    final query = await _db
        .collection('users/$uid/leaveBalances')
        .where('type', isEqualTo: type)
        .get();

    if (query.docs.isNotEmpty) {
      LeaveBalance leaveBalance = LeaveBalance.fromJson( query.docs.first.data());
      double days = leaveBalance.days - newDays;
      await query.docs.first.reference.update({'days': days});
    } else {
      await _db.collection('users/$uid/leaveBalances').add({
        'type': type,
        'days': newDays,
      });
    }

    await fetchData(); // Refresh from DB
  }
}


