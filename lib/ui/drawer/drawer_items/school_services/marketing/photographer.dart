import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class PhotographerRequest extends StatefulWidget {
  static const String routeName = "PhotographerRequest";

  const PhotographerRequest({super.key});

  @override
  State<PhotographerRequest> createState() => _PhotographerRequestState();
}

class _PhotographerRequestState extends State<PhotographerRequest> {

  final _formKey = GlobalKey<FormState>();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String mediaType = "Photos";
  String usageType = "Social Media";

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController otherUsageController = TextEditingController(); // ⭐ NEW

  /// ================= DATE PICKER =================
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

  /// ================= TIME PICKER =================
  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  /// ================= CLEAR FORM =================
  void clearForm() {
    setState(() {
      selectedDate = null;
      selectedTime = null;
      mediaType = "Photos";
      usageType = "Social Media";
      descriptionController.clear();
      locationController.clear();
      otherUsageController.clear();
    });
  }

  /// ================= SUBMIT =================
  Future<void> submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date and time")),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Request"),
        content: const Text("Are you sure you want to submit this request?"),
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
      // TODO SEND TO API

      clearForm();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request Submitted Successfully")),
      );
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Marketing Documentation Request"),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ===== DESCRIPTION =====
              _sectionTitle("Event Description"),

              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                validator: (value) =>
                value == null || value.isEmpty
                    ? "Please enter description"
                    : null,
                decoration: const InputDecoration(
                  hintText: "Describe exactly what you need...",
                ),
              ),

              SizedBox(height: 20.h),

              /// ===== MEDIA TYPE =====
              _sectionTitle("Media Type"),

              Wrap(
                spacing: 10.w,
                children: [
                  _choiceChip("Photos"),
                  _choiceChip("Video"),
                  _choiceChip("Both"),
                ],
              ),

              SizedBox(height: 20.h),

              /// ===== USAGE TYPE =====
              _sectionTitle("Usage Purpose"),

              DropdownButtonFormField(
                initialValue: usageType,
                items: const [
                  DropdownMenuItem(value: "Social Media", child: Text("Social Media")),
                  DropdownMenuItem(value: "Parents Letters", child: Text("Parents Letters")),
                  DropdownMenuItem(value: "Internal Documentation", child: Text("Internal Documentation")),
                  DropdownMenuItem(value: "Other", child: Text("Other")),
                ],
                onChanged: (value) {
                  setState(() {
                    usageType = value!;
                    if (usageType != "Other") {
                      otherUsageController.clear(); // ⭐ clear when hidden
                    }
                  });
                },
              ),

              /// ⭐ OTHER FIELD APPEARS HERE
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: usageType == "Other"
                    ? Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: TextFormField(
                    controller: otherUsageController,
                    validator: (value) {
                      if (usageType == "Other" &&
                          (value == null || value.isEmpty)) {
                        return "Please specify usage";
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: "Specify Other Usage",
                    ),
                  ),
                )
                    : const SizedBox(),
              ),

              SizedBox(height: 20.h),

              /// ===== DATE =====
              _sectionTitle("Event Date"),
              _dateField(),

              SizedBox(height: 20.h),

              /// ===== TIME =====
              _sectionTitle("Event Time"),
              _timeField(),

              SizedBox(height: 20.h),

              /// ===== LOCATION =====
              _sectionTitle("Event Location"),

              TextFormField(
                controller: locationController,
                validator: (value) =>
                value == null || value.isEmpty
                    ? "Please enter location"
                    : null,
                decoration: const InputDecoration(
                  hintText: "Enter exact location...",
                ),
              ),

              SizedBox(height: 30.h),

              /// ===== BUTTONS =====
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: submitRequest,
                      child: const Text("Submit"),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: clearForm,
                      child: const Text("Clear"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  /// ================= CHOICE CHIP =================
  Widget _choiceChip(String label) {
    final isSelected = mediaType == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => mediaType = label);
      },
    );
  }

  /// ================= SECTION TITLE =================
  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// ================= DATE FIELD =================
  Widget _dateField() {
    return InkWell(
      onTap: pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: "Select Date"),
        child: Text(
          selectedDate == null
              ? "Tap to choose date"
              : DateFormat.yMMMd().format(selectedDate!),
        ),
      ),
    );
  }

  /// ================= TIME FIELD =================
  Widget _timeField() {
    return InkWell(
      onTap: pickTime,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: "Select Time"),
        child: Text(
          selectedTime == null
              ? "Tap to choose time"
              : selectedTime!.format(context),
        ),
      ),
    );
  }
}