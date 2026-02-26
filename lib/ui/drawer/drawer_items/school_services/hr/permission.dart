import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class Permissions extends StatefulWidget {
  static const String routeName = "Permissions";

  const Permissions({super.key});

  @override
  State<Permissions> createState() => _PermissionsState();
}

class _PermissionsState extends State<Permissions> {
  /// ===== MOCK API DATA (replace later) =====
  int annualDays = 14;
  int casualDays = 3;

  /// ===== UI STATE =====
  bool isDayPermission = true;

  /// Day permission
  String deductionType = 'Casual';
  String dayReason = 'Sick';
  DateTime? fromDate;
  DateTime? toDate;
  final TextEditingController dayDescCtrl = TextEditingController();
  final TextEditingController dayReplacementCtrl = TextEditingController();

  /// Hour permission
  String hourReason = 'Personal';
  String hourType = 'In';
  DateTime? hourDate;
  TimeOfDay? fromTime;
  TimeOfDay? toTime;
  final TextEditingController hourReplacementCtrl = TextEditingController();

  /// ===== HELPERS =====
  Future<void> pickDate(BuildContext context, Function(DateTime) onPicked) async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) onPicked(date);
  }

  Future<void> pickTime(BuildContext context, Function(TimeOfDay) onPicked) async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time != null) onPicked(time);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions'),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// ===== BALANCE CARDS =====
            Row(
              children: [
                _balanceCard('Annual Days', annualDays, cs.primary),
                SizedBox(width: 12.w),
                _balanceCard('Casual Days', casualDays, cs.secondary),
              ],
            ),

            SizedBox(height: 24.h),

            /// ===== TYPE SWITCH =====
            Center(
              child: ToggleButtons(
                isSelected: [isDayPermission, !isDayPermission],
                onPressed: (index) {
                  setState(() => isDayPermission = index == 0);
                },
                borderRadius: BorderRadius.circular(12),
                children: const [
                  Padding(padding: EdgeInsets.all(12), child: Text('Day Permission')),
                  Padding(padding: EdgeInsets.all(12), child: Text('Hour Permission')),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            /// ===== DAY PERMISSION =====
            if (isDayPermission) ...[
              _sectionTitle('Day Permission'),

              _dropdown(
                label: 'Deduction Type',
                value: deductionType,
                items: ['Casual', 'Salary', 'Annual'],
                onChanged: (v) => setState(() => deductionType = v),
              ),

              _dropdown(
                label: 'Reason',
                value: dayReason,
                items: ['Sick', 'Family', 'Personal', 'Other'],
                onChanged: (v) => setState(() => dayReason = v),
              ),

              _textField(dayDescCtrl, 'Description'),

              _dateField(
                'From Date',
                fromDate,
                    () => pickDate(context, (d) => setState(() => fromDate = d)),
              ),

              _dateField(
                'To Date',
                toDate,
                    () => pickDate(context, (d) => setState(() => toDate = d)),
              ),

              _textField(dayReplacementCtrl, 'Replacement Employee'),
            ],

            /// ===== HOUR PERMISSION =====
            if (!isDayPermission) ...[
              _sectionTitle('Hour Permission'),

              _dropdown(
                label: 'Reason',
                value: hourReason,
                items: ['Personal', 'Work Task'],
                onChanged: (v) => setState(() => hourReason = v),
              ),

              _dropdown(
                label: 'Permission Type',
                value: hourType,
                items: ['In', 'During', 'Out'],
                onChanged: (v) => setState(() => hourType = v),
              ),

              _dateField(
                'Date',
                hourDate,
                    () => pickDate(context, (d) => setState(() => hourDate = d)),
              ),

              Row(
                children: [
                  Expanded(
                    child: _timeField(
                      'From',
                      fromTime,
                          () => pickTime(context, (t) => setState(() => fromTime = t)),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _timeField(
                      'To',
                      toTime,
                          () => pickTime(context, (t) => setState(() => toTime = t)),
                    ),
                  ),
                ],
              ),

              _textField(hourReplacementCtrl, 'Replacement Employee'),
            ],

            SizedBox(height: 32.h),

            /// ===== SUBMIT =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Submit Permission'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ===== UI COMPONENTS =====

  Widget _balanceCard(String title, int value, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(title),
            SizedBox(height: 8.h),
            Text('$value', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => onChanged(v!),
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _dateField(String label, DateTime? date, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Text(date == null ? 'Select date' : DateFormat.yMMMd().format(date)),
        ),
      ),
    );
  }

  Widget _timeField(String label, TimeOfDay? time, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Text(time == null ? 'Select time' : time.format(context)),
        ),
      ),
    );
  }
}