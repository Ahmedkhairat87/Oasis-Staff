import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class DailyAppointment extends StatefulWidget {
  static const String routeName = "DailyAppointment";

  const DailyAppointment({super.key});

  @override
  State<DailyAppointment> createState() => _DailyAppointmentState();
}

class _DailyAppointmentState extends State<DailyAppointment> {

  final _formKey = GlobalKey<FormState>();

  /// ================= STATE =================
  String building = "National";
  String? selectedClass;
  String? selectedEmployee;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  /// Students selection
  List<String> selectedStudents = [];

  /// ================= MOCK API DATA =================
  final List<String> classes = ["Class A", "Class B", "Class C"];

  final Map<String, List<String>> studentsByClass = {
    "Class A": ["Student 1", "Student 2", "Student 3"],
    "Class B": ["Student 4", "Student 5"],
    "Class C": ["Student 6", "Student 7", "Student 8"],
  };

  final List<String> employees = [
    "Mr. Ahmed",
    "Ms. Mona",
    "Dr. Khaled",
  ];

  List<String> get students => studentsByClass[selectedClass] ?? [];

  /// ================= HELPERS =================

  void toggleStudent(String student) {
    setState(() {
      if (selectedStudents.contains(student)) {
        selectedStudents.remove(student);
      } else {
        selectedStudents.add(student);
      }
    });
  }

  void selectAllStudents() {
    setState(() {
      selectedStudents = List.from(students);
    });
  }

  void clearStudents() {
    setState(() {
      selectedStudents.clear();
    });
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  /// ================= SUBMIT =================
  Future<void> submit() async {

    if (!_formKey.currentState!.validate()) return;

    if (selectedStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select at least one student")),
      );
      return;
    }

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date & time")),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Appointment"),
        content: const Text("Submit group appointment request?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Submit"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      /// TODO CONNECT TO API

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Appointment Submitted")),
      );
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Group Parent Appointment"),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ===== BUILDING =====
              _title("Section"),

              Row(
                children: [
                  _radioBuilding("National"),
                  _radioBuilding("International"),
                ],
              ),

              SizedBox(height: 20.h),

              /// ===== CATEGORY FIXED =====
              _title("Category"),
              const Chip(label: Text("Parents")),

              SizedBox(height: 20.h),

              /// ===== CLASS =====
              _title("Select Class"),

              DropdownButtonFormField(
                initialValue: selectedClass,
                items: classes.map((e)=>DropdownMenuItem(
                  value: e,
                  child: Text(e),
                )).toList(),
                onChanged: (v){
                  setState(() {
                    selectedClass = v;
                    selectedStudents.clear();
                  });
                },
                validator: (v)=>v==null?"Select class":null,
              ),

              SizedBox(height: 20.h),

              /// ===== STUDENTS MULTI SELECT =====
              if(selectedClass != null)...[

                _title("Class Students"),

                Row(
                  children: [
                    TextButton(
                      onPressed: selectAllStudents,
                      child: const Text("Select All"),
                    ),
                    TextButton(
                      onPressed: clearStudents,
                      child: const Text("Clear"),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                Container(
                  height: 250.h,
                  decoration: BoxDecoration(
                    border: Border.all(color: cs.outline),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (_, index){

                      final student = students[index];
                      final isSelected =
                      selectedStudents.contains(student);

                      return CheckboxListTile(
                        value: isSelected,
                        title: Text(student),
                        onChanged: (_)=>toggleStudent(student),
                      );
                    },
                  ),
                ),
              ],

              SizedBox(height: 20.h),

              /// ===== MEETING WITH =====
              _title("Meeting With"),

              DropdownButtonFormField(
                initialValue: selectedEmployee,
                items: employees.map((e)=>DropdownMenuItem(
                  value: e,
                  child: Text(e),
                )).toList(),
                onChanged: (v)=>setState(()=>selectedEmployee=v),
                validator: (v)=>v==null?"Select employee":null,
              ),

              SizedBox(height: 20.h),

              /// ===== DATE =====
              _title("Visit Date"),
              _dateField(),

              SizedBox(height: 20.h),

              /// ===== TIME =====
              _title("Visit Time"),
              _timeField(),

              SizedBox(height: 30.h),

              ElevatedButton(
                onPressed: submit,
                child: const Text("Submit Appointment"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= SMALL WIDGETS =================

  Widget _title(String t){
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _radioBuilding(String value){
    return Expanded(
      child: RadioListTile(
        value: value,
        groupValue: building,
        title: Text(value),
        onChanged: (v)=>setState(()=>building=v!),
      ),
    );
  }

  Widget _dateField(){
    return InkWell(
      onTap: pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: "Select Date"),
        child: Text(
          selectedDate == null
              ? "Tap to choose"
              : DateFormat.yMMMd().format(selectedDate!),
        ),
      ),
    );
  }

  Widget _timeField(){
    return InkWell(
      onTap: pickTime,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: "Select Time"),
        child: Text(
          selectedTime == null
              ? "Tap to choose"
              : selectedTime!.format(context),
        ),
      ),
    );
  }
}