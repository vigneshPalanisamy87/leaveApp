
import 'package:flutter/material.dart';
import 'package:leave_app/LeaveRequest.dart';
import 'package:provider/provider.dart';

import 'LeaveProvider.dart';

class LeaveRequestPage extends StatefulWidget {
  @override
  _LeaveRequestPageState createState() => _LeaveRequestPageState();
}

class _LeaveRequestPageState extends State<LeaveRequestPage> {
  final _formKey = GlobalKey<FormState>();
  String leaveCategory = 'Annual Leave';
  String? leaveDuration = 'Full day';
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  TextEditingController commentsController = TextEditingController();

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != (isStart ? startDate : endDate)) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    bool isFormValid = leaveCategory.isNotEmpty;
    double leaveDays = endDate.difference(startDate).inDays.toDouble();
    LeaveRequest leaveRequest = LeaveRequest(type: leaveCategory, status: "PENDING", date: startDate, totalDays: leaveDays == 0 ? 1 : leaveDays);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave request'),
        leading: const BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Leave Category Dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Leave Category',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                value: leaveCategory,
                items: ['Annual Leave', 'Medical Leave', 'Floating Holiday']
                    .map((category) => DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    leaveCategory = value!;
                  });
                },
                validator: (value) => value == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Start Date
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Start date',
                  border: OutlineInputBorder(),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${startDate.day}/${startDate.month}/${startDate.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(context, true),
                ),
              ),
              const SizedBox(height: 16),

              // Leave Duration Dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Leave Duration',
                  border: OutlineInputBorder(),
                ),
                value: leaveDuration,
                items: ['Full day', 'Half day']
                    .map((duration) => DropdownMenuItem<String>(
                  value: duration,
                  child: Text(duration),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    leaveDuration = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // End Date
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'End date',
                  border: OutlineInputBorder(),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${endDate.day}/${endDate.month}/${endDate.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(context, false),
                ),
              ),
              const SizedBox(height: 16),

              // Comments
              TextFormField(
                controller: commentsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comments',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Add attachment
              Row(
                children: const [
                  Icon(Icons.add, color: Colors.purple),
                  SizedBox(width: 8),
                  Text(
                    'Add attachment',
                    style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Accepts jpeg, png, pdf file types\nMaximum file size 10MB',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: ElevatedButton(
            onPressed: isFormValid ? () {
             leaveProvider.addLeaveRequest(leaveRequest);
             leaveProvider.updateBalance(leaveRequest.type, leaveRequest.totalDays);
             Navigator.pop(context);
            } : null,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit'),
          ),
        ),
      ),
    );
  }
}
