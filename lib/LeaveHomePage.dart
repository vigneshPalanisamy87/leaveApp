import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:leave_app/LeaveBalance.dart';
import 'package:leave_app/LeaveRequest.dart';
import 'package:leave_app/LeaveRequestPage.dart';
import 'package:provider/provider.dart';

import 'LeaveProvider.dart';

class LeaveHomePage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final leaveBalances = leaveProvider.leaveBalances;
    final leaveRequests = leaveProvider.leaveRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Application'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("My Leave Balances", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...leaveBalances.map((leave) => Card(
            child: ListTile(
              title: Text(leave.type),
              trailing: Text('${leave.days.toStringAsFixed(2)} days'),
            ),
          )),
          const SizedBox(height: 20),
          const Text("My Leave Requests", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...leaveRequests.map((request) => leaveRequestCard(request)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to LeaveRequestPage()
      Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (ct) => LeaveRequestPage(),
          ));
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Leave request'),
      ),
    );
  }

  static Widget leaveRequestCard(LeaveRequest request) {
    return Card(
      child: ListTile(
        title: Text(request.type),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            _statusRow("Status", request.status),
            _subtitleRow("Leave date", '${request.date.day}/${request.date.month}/${request.date.year}'),
            _subtitleRow("Total Days", '${request.totalDays}'),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  static Widget _tab(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade100 : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.black : Colors.black54,
          ),
        ),
      ),
    );
  }

  static Widget _statusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          value == "approved"
              ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(value,
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          )
              : Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  static Widget _subtitleRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value),
        ],
      ),
    );
  }

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
}
