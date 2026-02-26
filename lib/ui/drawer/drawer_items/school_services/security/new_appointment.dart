import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class NewAppointment extends StatefulWidget {
  static const String routeName = "NewAppointment";

  const NewAppointment({super.key});

  @override
  State<NewAppointment> createState() => _NewAppointmentState();
}

class _NewAppointmentState extends State<NewAppointment> {

  final _formKey = GlobalKey<FormState>();

  /// ================= GENERAL =================
  String building = "National";
  String category = "Parent";

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String? selectedEmployee;

  /// ================= PARENT DATA =================
  String? selectedClass;
  String? selectedStudent;

  final TextEditingController visitor1 = TextEditingController();
  final TextEditingController visitor2 = TextEditingController();

  /// ================= MULTI VISITORS =================
  List<TextEditingController> visitors = [];

  final TextEditingController companyName = TextEditingController();
  final TextEditingController universityName = TextEditingController();

  /// ================= MOCK API DATA =================
  final List<String> classes = ["Class A", "Class B", "Class C"];

  final Map<String, List<String>> students = {
    "Class A": ["Student 1", "Student 2"],
    "Class B": ["Student 3", "Student 4"],
    "Class C": ["Student 5"],
  };

  final List<String> employees = [
    "Mr. Ahmed",
    "Ms. Mona",
    "Dr. Khaled"
  ];

  /// ================= HELPERS =================

  void addVisitor(int max) {
    if (visitors.length >= max) return;

    setState(() {
      visitors.add(TextEditingController());
    });
  }

  void removeVisitor(int index) {
    setState(() {
      visitors[index].dispose();
      visitors.removeAt(index);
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

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date & time")),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Appointment"),
        content: const Text("Are you sure you want to submit?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context,false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context,true),
            child: const Text("Submit"),
          ),
        ],
      ),
    );

    if(confirm == true){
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
        title: const Text("Daily Visitor Appointment"),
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
              _title("Building"),

              Row(
                children: [
                  _radioBuilding("National"),
                  _radioBuilding("International"),
                ],
              ),

              SizedBox(height: 20.h),

              /// ===== CATEGORY =====
              _title("Visitor Category"),

              DropdownButtonFormField(
                initialValue: category,
                items: const [
                  DropdownMenuItem(value: "Parent", child: Text("Parent")),
                  DropdownMenuItem(value: "New Comer", child: Text("New Comer")),
                  DropdownMenuItem(value: "Company", child: Text("Company")),
                  DropdownMenuItem(value: "University", child: Text("University")),
                  DropdownMenuItem(value: "Teachers", child: Text("Teachers")),
                ],
                onChanged: (v){
                  setState(() {
                    category = v!;
                    visitors.clear();
                  });
                },
              ),

              SizedBox(height: 20.h),

              /// ================= PARENT =================
              if(category == "Parent") ...[
                _title("Student Class"),

                DropdownButtonFormField(
                  initialValue: selectedClass,
                  items: classes.map((e)=>DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  )).toList(),
                  onChanged: (v){
                    setState(() {
                      selectedClass = v;
                      selectedStudent = null;
                    });
                  },
                  validator: (v)=>v==null?"Select class":null,
                ),

                SizedBox(height: 12.h),

                _title("Student Name"),

                DropdownButtonFormField(
                  initialValue: selectedStudent,
                  items: (students[selectedClass] ?? [])
                      .map((e)=>DropdownMenuItem(value:e,child: Text(e)))
                      .toList(),
                  onChanged: (v)=>setState(()=>selectedStudent=v),
                  validator: (v)=>v==null?"Select student":null,
                ),

                SizedBox(height: 12.h),

                _title("Visitor 1"),

                TextFormField(
                  controller: visitor1,
                  validator: (v)=>v!.isEmpty?"Required":null,
                ),

                SizedBox(height: 12.h),

                _title("Visitor 2 (Optional)"),

                TextFormField(controller: visitor2),
              ],

              /// ================= OTHER CATEGORIES =================
              if(category != "Parent") ...[

                if(category == "Company") ...[
                  _title("Company Name"),
                  TextFormField(
                    controller: companyName,
                    validator: (v)=>v!.isEmpty?"Required":null,
                  ),
                  SizedBox(height: 12.h),
                ],

                if(category == "University") ...[
                  _title("University Name"),
                  TextFormField(
                    controller: universityName,
                    validator: (v)=>v!.isEmpty?"Required":null,
                  ),
                  SizedBox(height: 12.h),
                ],

                _title("Visitors"),

                ...List.generate(visitors.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: visitors[index],
                            decoration: InputDecoration(
                              labelText: "Visitor ${index+1}",
                            ),
                            validator: (v)=>v!.isEmpty?"Required":null,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete,color: Colors.red),
                          onPressed: ()=>removeVisitor(index),
                        )
                      ],
                    ),
                  );
                }),

                ElevatedButton.icon(
                  onPressed: ()=>addVisitor(10),
                  icon: const Icon(Icons.add),
                  label: const Text("Add Visitor"),
                ),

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
              ],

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
      child: Text(t,style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
      )),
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