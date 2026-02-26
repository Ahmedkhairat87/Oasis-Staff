import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class StudentPermission extends StatefulWidget {
  static const String routeName = "StudentPermission";

  const StudentPermission({super.key});

  @override
  State<StudentPermission> createState() => _StudentPermissionState();
}

class _StudentPermissionState extends State<StudentPermission> {

  /// ===== MOCK API DATA =====

  String building = "National";
  String? selectedClass;

  List<String> classes = [
    "Grade 1A",
    "Grade 1B",
    "Grade 2A",
    "Grade 3A",
  ];

  Map<String, List<String>> studentsByClass = {
    "Grade 1A": ["Omar Ahmed", "Ali Mohamed", "Youssef Samir"],
    "Grade 1B": ["Adam Khaled", "Karim Nabil"],
    "Grade 2A": ["Sara Mahmoud", "Laila Hassan"],
    "Grade 3A": ["Mariam Adel", "Nada Emad"],
  };

  /// ===== Selected Students Data =====
  Map<String, StudentPermissionModel> selectedStudents = {};

  List<String> get students =>
      selectedClass == null ? [] : studentsByClass[selectedClass]!;

  /// ===== DATE & TIME PICKERS =====

  Future<DateTime?> pickDate() async {
    return await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
  }

  Future<TimeOfDay?> pickTime() async {
    return await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
  }

  /// ===== SUBMIT =====
  Future<void> submit() async {

    if (selectedStudents.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Permissions"),
        content: const Text("Confirm sending permissions to security?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Submit"))
        ],
      ),
    );

    if (confirm == true) {
      /// TODO SEND TO API

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permissions Submitted")),
      );
    }
  }

  /// ===== UI =====
  @override
  Widget build(BuildContext context) {

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Permission"),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// ===== BUILDING =====
            _sectionTitle("Building"),

            DropdownButtonFormField(
              initialValue: building,
              items: const [
                DropdownMenuItem(value: "Maternalle", child: Text("Maternalle")),
                DropdownMenuItem(value: "PYP-MYP-DP", child: Text("PYP-MYP-DP")),
                DropdownMenuItem(value: "National", child: Text("National")),
              ],
              onChanged: (v) => setState(() => building = v!),
            ),

            SizedBox(height: 20.h),

            /// ===== CLASS =====
            _sectionTitle("Class"),

            DropdownButtonFormField<String>(
              initialValue: selectedClass,
              hint: const Text("Select Class"),
              items: classes
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  selectedClass = v;
                  selectedStudents.clear();
                });
              },
            ),

            SizedBox(height: 20.h),

            /// ===== STUDENTS LIST =====
            if (students.isNotEmpty)
              ...students.map((student) => _studentTile(student)),

            SizedBox(height: 20.h),

            ElevatedButton(
              onPressed: submit,
              child: const Text("Submit Permissions"),
            ),
          ],
        ),
      ),
    );
  }

  /// ===== STUDENT TILE =====
  Widget _studentTile(String studentName) {
    final isSelected = selectedStudents.containsKey(studentName);
    final model = selectedStudents[studentName];

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      child: ExpansionTile(
        initiallyExpanded: isSelected,
        showTrailingIcon: isSelected, // 👈 Hide arrow when not selected

        title: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    selectedStudents[studentName] =
                        StudentPermissionModel();
                  } else {
                    selectedStudents.remove(studentName);
                  }
                });
              },
            ),
            Text(studentName),
          ],
        ),

        children: isSelected ? [_studentForm(model!)] : [],
      ),
    );
  }

  /// ===== STUDENT FORM =====
  Widget _studentForm(StudentPermissionModel model) {

    return Padding(
      padding: EdgeInsets.all(12.r),
      child: Column(
        children: [

          /// REASON
          DropdownButtonFormField(
            initialValue: model.reason,
            hint: const Text("Reason"),
            items: const [
              DropdownMenuItem(
                  value: "Health issue", child: Text("Health issue")),
              DropdownMenuItem(
                  value: "Embassy appointment",
                  child: Text("Embassy appointment")),
              DropdownMenuItem(
                  value: "Sports championship",
                  child: Text("Sports championship")),
              DropdownMenuItem(
                  value: "Emergency", child: Text("Emergency")),
            ],
            onChanged: (v) => setState(() => model.reason = v!),
          ),

          SizedBox(height: 10.h),

          /// TYPE
          DropdownButtonFormField(
            initialValue: model.permissionType,
            items: const [
              DropdownMenuItem(value: "In", child: Text("In")),
              DropdownMenuItem(value: "Out", child: Text("Out")),
              DropdownMenuItem(value: "Out & In", child: Text("Out & In")),
            ],
            onChanged: (v) => setState(() => model.permissionType = v!),
          ),

          SizedBox(height: 10.h),

          /// EXIT DATE
          _dateField(
            label: "Exit Date",
            date: model.exitDate,
            onTap: () async {
              final d = await pickDate();
              if (d != null) {
                setState(() => model.exitDate = d);
              }
            },
          ),

          SizedBox(height: 10.h),

          /// EXIT TIME
          _timeField(
            label: "Exit Time",
            time: model.exitTime,
            onTap: () async {
              final t = await pickTime();
              if (t != null) {
                setState(() => model.exitTime = t);
              }
            },
          ),

          SizedBox(height: 10.h),

          /// RETURN TIME (ONLY IF OUT & IN)
          if (model.permissionType == "Out & In")
            _timeField(
              label: "Return Time",
              time: model.returnTime,
              onTap: () async {
                final t = await pickTime();
                if (t != null) {
                  setState(() => model.returnTime = t);
                }
              },
            ),

          SizedBox(height: 10.h),

          /// REMARK
          TextField(
            decoration: const InputDecoration(labelText: "Remark"),
            onChanged: (v) => model.remark = v,
          ),
        ],
      ),
    );
  }

  /// ===== SMALL WIDGETS =====
  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(text,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          date == null
              ? "Select Date"
              : DateFormat.yMMMd().format(date),
        ),
      ),
    );
  }

  Widget _timeField({
    required String label,
    required TimeOfDay? time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          time == null ? "Select Time" : time.format(context),
        ),
      ),
    );
  }
}

/// ===== MODEL =====
class StudentPermissionModel {
  String reason = "Health issue";
  String permissionType = "Out";

  DateTime? exitDate;
  TimeOfDay? exitTime;
  TimeOfDay? returnTime;

  String remark = "";
}