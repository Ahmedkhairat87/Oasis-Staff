import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class SecurityHistoryAndModifications extends StatefulWidget {
  static const String routeName = "SecurityHistoryAndModifications";

  const SecurityHistoryAndModifications({super.key});

  @override
  State<SecurityHistoryAndModifications> createState() =>
      _SecurityHistoryAndModificationsState();
}

class _SecurityHistoryAndModificationsState
    extends State<SecurityHistoryAndModifications> {

  /// ================= FILTER STATE =================
  DateTime? fromDate;
  DateTime? toDate;
  String building = "National";

  /// ================= MOCK API DATA =================
  /// Replace later with API response
  List<Map<String, dynamic>> appointments = [
    {
      "visitor": "Parent of Student 1",
      "class": "Class A",
      "meetingWith": "Mr. Ahmed",
      "building": "National",
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "status": "Completed"
    },
    {
      "visitor": "University Delegation",
      "class": "-",
      "meetingWith": "Dr. Khaled",
      "building": "International",
      "date": DateTime.now().add(const Duration(days: 2)),
      "status": "Open"
    },
    {
      "visitor": "Company Visit",
      "class": "-",
      "meetingWith": "Ms. Mona",
      "building": "National",
      "date": DateTime.now(),
      "status": "Cancelled"
    },
  ];

  /// ================= FILTER LOGIC =================
  List<Map<String, dynamic>> get filteredAppointments {
    return appointments.where((app) {
      final DateTime date = app["date"];

      if (app["building"] != building) return false;

      if (fromDate != null && date.isBefore(fromDate!)) return false;
      if (toDate != null && date.isAfter(toDate!)) return false;

      return true;
    }).toList();
  }

  /// ================= PICKERS =================
  Future<void> pickFromDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => fromDate = date);
    }
  }

  Future<void> pickToDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => toDate = date);
    }
  }

  /// ================= STATUS COLOR =================
  Color statusColor(String status, ColorScheme cs) {
    switch (status) {
      case "Completed":
        return Colors.green;
      case "Open":
        return Colors.orange;
      case "Cancelled":
        return Colors.red;
      default:
        return cs.primary;
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {

    final cs = Theme.of(context).colorScheme;
    final data = filteredAppointments;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Appointment History"),
        backgroundColor: cs.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [

            /// ===== FILTER SECTION =====
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  children: [

                    /// FROM DATE
                    _dateField("From Date", fromDate, pickFromDate),

                    SizedBox(height: 12.h),

                    /// TO DATE
                    _dateField("To Date", toDate, pickToDate),

                    SizedBox(height: 12.h),

                    /// BUILDING
                    Row(
                      children: [
                        _radioBuilding("National"),
                        _radioBuilding("International"),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),

            /// ===== RESULTS =====
            Expanded(
              child: data.isEmpty
                  ? _emptyState()
                  : ListView.builder(
                itemCount: data.length,
                itemBuilder: (_, index) {
                  final app = data[index];

                  return _appointmentCard(app, cs);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= APPOINTMENT CARD =================
  Widget _appointmentCard(
      Map<String, dynamic> app, ColorScheme cs) {

    final String status = app["status"];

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

            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  app["visitor"],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
                Chip(
                  label: Text(status),
                  backgroundColor:
                  statusColor(status, cs).withOpacity(.15),
                  labelStyle: TextStyle(
                    color: statusColor(status, cs),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            Text("Class: ${app["class"]}"),
            Text("Meeting With: ${app["meetingWith"]}"),
            Text("Building: ${app["building"]}"),
            Text(
              "Date: ${DateFormat.yMMMd().add_jm().format(app["date"])}",
            ),
          ],
        ),
      ),
    );
  }

  /// ================= EMPTY STATE =================
  Widget _emptyState() {
    return Center(
      child: Text(
        "No appointments found",
        style: TextStyle(fontSize: 16.sp),
      ),
    );
  }

  /// ================= DATE FIELD =================
  Widget _dateField(
      String title, DateTime? date, VoidCallback onTap) {

    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: title),
        child: Text(
          date == null
              ? "Tap to select"
              : DateFormat.yMMMd().format(date),
        ),
      ),
    );
  }

  /// ================= BUILDING RADIO =================
  Widget _radioBuilding(String value) {
    return Expanded(
      child: RadioListTile(
        value: value,
        groupValue: building,
        title: Text(value),
        onChanged: (v) => setState(() => building = v!),
      ),
    );
  }
}