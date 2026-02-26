import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class DailyService extends StatefulWidget {
  static const String routeName = "DailyService";

  const DailyService({super.key});

  @override
  State<DailyService> createState() => _DailyServiceState();
}

class _DailyServiceState extends State<DailyService>
    with SingleTickerProviderStateMixin {
  /// ================= STATE =================
  DateTime? selectedDate;
  String schoolDivision = 'National';
  String? selectedManagerId;
  String locationType = 'National';

  final TextEditingController locationDetailsCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();

  final List<File> attachedFiles = [];

  /// ================= MOCK MANAGERS =================
  final List<Map<String, String>> nationalManagers = [
    {'id': '1', 'name': 'Maintenance Manager'},
    {'id': '2', 'name': 'Safety Manager'},
    {'id': '3', 'name': 'Housekeeping Manager'},
    {'id': '4', 'name': 'Security Manager'},
  ];

  final List<Map<String, String>> internationalManagers = [
    {'id': '5', 'name': 'Intl Maintenance'},
    {'id': '6', 'name': 'Intl Safety'},
    {'id': '7', 'name': 'Intl Housekeeping'},
    {'id': '8', 'name': 'Intl Security'},
  ];

  List<Map<String, String>> get managers =>
      schoolDivision == 'National'
          ? nationalManagers
          : internationalManagers;

  /// ================= HELPERS =================

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> pickFiles() async {
    if (attachedFiles.length >= 5) return;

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
        if (attachedFiles.length > 5) {
          attachedFiles.removeRange(5, attachedFiles.length);
        }
      });
    }
  }

  void clearAll() {
    setState(() {
      selectedDate = null;
      schoolDivision = 'National';
      selectedManagerId = null;
      locationType = 'National';
      locationDetailsCtrl.clear();
      descriptionCtrl.clear();
      attachedFiles.clear();
    });
  }

  Future<void> submitConfirmation() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Submit Request'),
        content: const Text(
          'Are you sure you want to submit this service request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // TODO: send data to API
      clearAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request submitted successfully')),
      );
    }
  }

  /// ================= UI =================

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('General Service Request'),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Request Date'),
            _dateField(),

            SizedBox(height: 20.h),

            _sectionTitle('School Division'),
            Row(
              children: [
                _radioTile('National'),
                _radioTile('International'),
              ],
            ),

            SizedBox(height: 20.h),

            _sectionTitle('Assign To Manager'),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: managers.length,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 167.w, // 👈 controls WIDTH
                  mainAxisSpacing: 12.h,
                  crossAxisSpacing: 12.w,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final manager = managers[index];
                  final isSelected = selectedManagerId == manager['id'];

                  return AnimatedScale(
                    scale: isSelected ? 1.05 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => selectedManagerId = manager['id']),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? cs.primary : cs.outline,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: cs.primary.withOpacity(.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ]
                              : [],
                        ),
                        padding: EdgeInsets.all(12.r),
                        child: Center(
                          child: Text(
                            manager['name']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? cs.primary : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 24.h),

            _sectionTitle('Task Details'),

            DropdownButtonFormField<String>(
              initialValue: locationType,
              decoration: const InputDecoration(labelText: 'Location Type'),
              items: const [
                DropdownMenuItem(
                    value: 'International Maternal',
                    child: Text('International Maternal')),
                DropdownMenuItem(
                    value: 'International PYP/MYP/DP',
                    child: Text('International (PYP, MYP, DP)')),
                DropdownMenuItem(value: 'National', child: Text('National')),
              ],
              onChanged: (v) => setState(() => locationType = v!),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: locationDetailsCtrl,
              decoration:
              const InputDecoration(labelText: 'Location Details'),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: descriptionCtrl,
              maxLines: 4,
              decoration:
              const InputDecoration(labelText: 'Task Description'),
            ),

            SizedBox(height: 24.h),

            _sectionTitle('Attachments (Max 5)'),

            Wrap(
              spacing: 8.w,
              children: [
                ...attachedFiles.map(
                      (file) => Chip(
                    label: Text(file.path.split('/').last),
                    onDeleted: () =>
                        setState(() => attachedFiles.remove(file)),
                  ),
                ),
                if (attachedFiles.length < 5)
                  ActionChip(
                    label: const Text('Add File'),
                    onPressed: pickFiles,
                  ),
              ],
            ),

            SizedBox(height: 32.h),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: submitConfirmation,
                    child: const Text('Submit'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: OutlinedButton(
                    onPressed: clearAll,
                    child: const Text('Clear'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ================= SMALL WIDGETS =================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _dateField() {
    return InkWell(
      onTap: pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: 'Select Date'),
        child: Text(
          selectedDate == null
              ? 'Tap to select date'
              : DateFormat.yMMMd().format(selectedDate!),
        ),
      ),
    );
  }

  Widget _radioTile(String value) {
    return Expanded(
      child: RadioListTile<String>(
        title: Text(value),
        value: value,
        groupValue: schoolDivision,
        onChanged: (v) {
          setState(() {
            schoolDivision = v!;
            selectedManagerId = null;
          });
        },
      ),
    );
  }
}