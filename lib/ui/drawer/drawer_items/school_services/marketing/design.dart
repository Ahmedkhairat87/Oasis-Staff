import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class GraphicDesignRequest extends StatefulWidget {
  static const String routeName = "GraphicDesignRequest";

  const GraphicDesignRequest({super.key});

  @override
  State<GraphicDesignRequest> createState() =>
      _GraphicDesignRequestState();
}

class _GraphicDesignRequestState extends State<GraphicDesignRequest> {
  final _formKey = GlobalKey<FormState>();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  /// ===== DROPDOWN VALUES =====
  String usageType = "Social Media";
  String designType = "Real Photos";
  String designSize = "A4";

  /// ===== CONTROLLERS =====
  final descriptionCtrl = TextEditingController();

  final usageOtherCtrl = TextEditingController();
  final designTypeOtherCtrl = TextEditingController();
  final designSizeOtherCtrl = TextEditingController();

  List<File> attachedFiles = [];

  /// ================= DATE =================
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

  /// ================= TIME =================
  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  /// ================= FILE PICKER =================
  Future<void> pickFiles() async {
    if (attachedFiles.length >= 10) return;

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );

    if (result != null) {
      final files = result.paths
          .whereType<String>()
          .map((p) => File(p))
          .toList();

      setState(() {
        attachedFiles.addAll(files);
        if (attachedFiles.length > 10) {
          attachedFiles.removeRange(10, attachedFiles.length);
        }
      });
    }
  }

  /// ================= CLEAR =================
  void clearForm() {
    setState(() {
      selectedDate = null;
      selectedTime = null;
      usageType = "Social Media";
      designType = "Real Photos";
      designSize = "A4";

      descriptionCtrl.clear();
      usageOtherCtrl.clear();
      designTypeOtherCtrl.clear();
      designSizeOtherCtrl.clear();
      attachedFiles.clear();
    });
  }

  /// ================= SUBMIT =================
  Future<void> submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select deadline date & time")),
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
      clearForm();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Design Request Submitted")),
      );
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Graphic Design Request"),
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
              _sectionTitle("Design Description"),

              TextFormField(
                controller: descriptionCtrl,
                maxLines: 4,
                validator: (v) =>
                v == null || v.isEmpty
                    ? "Please enter description"
                    : null,
                decoration: const InputDecoration(
                  hintText: "Describe exactly what you need...",
                ),
              ),

              SizedBox(height: 20.h),

              /// ===== USAGE TYPE =====
              _sectionTitle("Usage Purpose"),
              _dropdownWithOther(
                value: usageType,
                items: const [
                  "Social Media",
                  "Flyer/Print",
                  "Internal Department",
                  "Other"
                ],
                onChanged: (v) {
                  setState(() {
                    usageType = v!;
                    if (usageType != "Other") usageOtherCtrl.clear();
                  });
                },
                controller: usageOtherCtrl,
                showOther: usageType == "Other",
              ),

              SizedBox(height: 20.h),

              /// ===== DESIGN TYPE =====
              _sectionTitle("Design Type"),
              _dropdownWithOther(
                value: designType,
                items: const ["Real Photos", "Illustrations", "Other"],
                onChanged: (v) {
                  setState(() {
                    designType = v!;
                    if (designType != "Other") designTypeOtherCtrl.clear();
                  });
                },
                controller: designTypeOtherCtrl,
                showOther: designType == "Other",
              ),

              SizedBox(height: 20.h),

              /// ===== SIZE =====
              _sectionTitle("Design Size"),
              _dropdownWithOther(
                value: designSize,
                items: const ["A2", "A3", "A4", "A5", "Other"],
                onChanged: (v) {
                  setState(() {
                    designSize = v!;
                    if (designSize != "Other") designSizeOtherCtrl.clear();
                  });
                },
                controller: designSizeOtherCtrl,
                showOther: designSize == "Other",
              ),

              SizedBox(height: 20.h),

              /// ===== ATTACHMENTS =====
              _sectionTitle("References (Max 10)"),

              Wrap(
                spacing: 8,
                children: [
                  ...attachedFiles.map(
                        (file) => Chip(
                      label: Text(file.path.split('/').last),
                      onDeleted: () =>
                          setState(() => attachedFiles.remove(file)),
                    ),
                  ),
                  if (attachedFiles.length < 10)
                    ActionChip(
                      label: const Text("Add File"),
                      onPressed: pickFiles,
                    ),
                ],
              ),

              SizedBox(height: 24.h),

              /// ===== DEADLINE =====
              _sectionTitle("Deadline Date"),
              _dateField(),

              SizedBox(height: 20.h),

              _sectionTitle("Deadline Time"),
              _timeField(),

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

  /// ================= DROPDOWN WITH OTHER =================
  Widget _dropdownWithOther({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required TextEditingController controller,
    required bool showOther,
  }) {
    return Column(
      children: [
        DropdownButtonFormField(
          initialValue: value,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: showOther
              ? Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: TextFormField(
              controller: controller,
              validator: (v) {
                if (showOther && (v == null || v.isEmpty)) {
                  return "Please specify";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: "Specify Other",
              ),
            ),
          )
              : const SizedBox(),
        )
      ],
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