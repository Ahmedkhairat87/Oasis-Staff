import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class StudentPermissionFollowUp extends StatefulWidget {
  static const String routeName = "StudentPermissionFollowUp";

  const StudentPermissionFollowUp({super.key});

  @override
  State<StudentPermissionFollowUp> createState() =>
      _StudentPermissionFollowUpState();
}

class _StudentPermissionFollowUpState
    extends State<StudentPermissionFollowUp> {

  /// ===== Filters =====
  String location = "National";
  DateTime? selectedDate;

  bool isLoading = false;

  /// ===== MOCK API DATA =====
  List<StudentPermissionRecord> permissions = [];

  /// ===== DATE PICKER =====
  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  /// ===== FETCH DATA =====
  Future<void> fetchPermissions() async {
    if (selectedDate == null) return;

    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 1)); // simulate API

    /// TODO Replace with real API call
    permissions = [
      StudentPermissionRecord(
        studentName: "Omar Ahmed",
        assignedBy: "Mr. Ahmed Soliman",
        permissionType: "Out",
        reason: "Health issue",
        remark: "with his father",
        date: selectedDate!,
        exitTime: const TimeOfDay(hour: 10, minute: 30),
        returnTime: null,
      ),
      StudentPermissionRecord(
        studentName: "Sara Mahmoud",
        assignedBy: "Ms. Dalia Samir",
        permissionType: "Out & In",
        reason: "Embassy appointment",
        remark: "with his driver",
        date: selectedDate!,
        exitTime: const TimeOfDay(hour: 9, minute: 15),
        returnTime: const TimeOfDay(hour: 12, minute: 30),
      ),
    ];

    setState(() => isLoading = false);
  }

  /// ===== STATUS COLOR =====
  Color statusColor(String type, ColorScheme cs) {
    switch (type) {
      case "In":
        return Colors.green;
      case "Out":
        return Colors.orange;
      case "Out & In":
        return Colors.blue;
      default:
        return cs.primary;
    }
  }

  /// ===== UI =====
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Permissions Follow Up"),
        backgroundColor: cs.primary,
      ),

      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [

            /// ===== FILTER CARD =====
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  children: [

                    /// LOCATION
                    DropdownButtonFormField(
                      initialValue: location,
                      decoration: const InputDecoration(
                        labelText: "Location",
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: "National", child: Text("National")),
                        DropdownMenuItem(
                            value: "Maternalle", child: Text("Maternalle")),
                        DropdownMenuItem(
                            value: "PYP-MYP-DP",
                            child: Text("PYP - MYP - DP")),
                      ],
                      onChanged: (v) => setState(() => location = v!),
                    ),

                    SizedBox(height: 12.h),

                    /// DATE
                    InkWell(
                      onTap: pickDate,
                      child: InputDecorator(
                        decoration:
                        const InputDecoration(labelText: "Select Date"),
                        child: Text(
                          selectedDate == null
                              ? "Tap to choose date"
                              : DateFormat.yMMMd().format(selectedDate!),
                        ),
                      ),
                    ),

                    SizedBox(height: 16.h),

                    /// OK BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: fetchPermissions,
                        child: const Text("OK"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),

            /// ===== RESULTS =====
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : permissions.isEmpty
                  ? const Center(
                child: Text("No permissions found"),
              )
                  : ListView.builder(
                itemCount: permissions.length,
                itemBuilder: (_, index) =>
                    _permissionCard(permissions[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ===== PERMISSION CARD =====
  Widget _permissionCard(StudentPermissionRecord record) {

    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// STUDENT + TYPE
            Row(
              children: [
                Expanded(
                  child: Text(
                    record.studentName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  backgroundColor:
                  statusColor(record.permissionType, cs)
                      .withOpacity(.15),
                  label: Text(
                    record.permissionType,
                    style: TextStyle(
                      color: statusColor(record.permissionType, cs),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            _infoRow("Assigned By", record.assignedBy),
            _infoRow(
                "Date", DateFormat.yMMMd().format(record.date)),
            _infoRow(
                "Exit Time", record.exitTime.format(context)),

            if (record.returnTime != null)
              _infoRow("Return Time",
                  record.returnTime!.format(context)),

            _infoRow("Reason", record.reason),

            if (record.remark.isNotEmpty)
              _infoRow("Remark", record.remark),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        children: [
          Text("$title: ",
              style:
              const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

/// ===== MODEL =====
class StudentPermissionRecord {
  final String studentName;
  final String assignedBy;
  final String permissionType;
  final String reason;
  final String remark;
  final DateTime date;
  final TimeOfDay exitTime;
  final TimeOfDay? returnTime;

  StudentPermissionRecord({
    required this.studentName,
    required this.assignedBy,
    required this.permissionType,
    required this.reason,
    required this.remark,
    required this.date,
    required this.exitTime,
    required this.returnTime,
  });
}