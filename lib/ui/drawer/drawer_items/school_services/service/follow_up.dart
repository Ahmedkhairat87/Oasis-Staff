import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class ServiceFollowUp extends StatefulWidget {
  static const String routeName = "ServiceFollowUp";

  const ServiceFollowUp({super.key});

  @override
  State<ServiceFollowUp> createState() => _ServiceFollowUpState();
}

class _ServiceFollowUpState extends State<ServiceFollowUp> {
  /// ================= FILTER STATE =================
  DateTime? fromDate;
  DateTime? toDate;
  String selectedStatus = 'All';

  /// ================= MOCK TASK DATA =================
  final List<Map<String, dynamic>> tasks = [
    {
      'title': 'Fix Classroom AC',
      'manager': 'Maintenance Manager',
      'status': 'In Progress',
      'progress': 0.6,
      'date': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'title': 'Broken Door Repair',
      'manager': 'Safety Manager',
      'status': 'Completed',
      'progress': 1.0,
      'date': DateTime.now().subtract(const Duration(days: 3)),
    },
    {
      'title': 'Cleaning Request',
      'manager': 'Housekeeping Manager',
      'status': 'Delayed',
      'progress': 0.3,
      'date': DateTime.now().subtract(const Duration(days: 5)),
    },
    {
      'title': 'Security Gate Access',
      'manager': 'Security Manager',
      'status': 'Refused',
      'progress': 0.0,
      'date': DateTime.now().subtract(const Duration(days: 2)),
    },
  ];

  /// ================= HELPERS =================

  Future<void> pickFromDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => fromDate = date);
  }

  Future<void> pickToDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: fromDate ?? DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => toDate = date);
  }

  Color statusColor(String status, ColorScheme cs) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return cs.primary;
      case 'Delayed':
        return Colors.orange;
      case 'Refused':
        return Colors.red;
      default:
        return cs.outline;
    }
  }

  List<Map<String, dynamic>> get filteredTasks {
    return tasks.where((task) {
      final date = task['date'] as DateTime;

      if (fromDate != null && date.isBefore(fromDate!)) return false;
      if (toDate != null && date.isAfter(toDate!)) return false;

      if (selectedStatus != 'All' &&
          task['status'] != selectedStatus) {
        return false;
      }

      return true;
    }).toList();
  }

  /// ================= UI =================

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Follow Up'),
        backgroundColor: cs.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ===== FILTER SECTION =====
            _sectionTitle('Filter Tasks'),

            Row(
              children: [
                Expanded(child: _dateBox('From', fromDate, pickFromDate)),
                SizedBox(width: 12.w),
                Expanded(child: _dateBox('To', toDate, pickToDate)),
              ],
            ),

            SizedBox(height: 12.h),

            DropdownButtonFormField<String>(
              initialValue: selectedStatus,
              decoration: const InputDecoration(labelText: 'Task Status'),
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All')),
                DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                DropdownMenuItem(value: 'Delayed', child: Text('Delayed')),
                DropdownMenuItem(value: 'Refused', child: Text('Refused')),
              ],
              onChanged: (v) => setState(() => selectedStatus = v!),
            ),

            SizedBox(height: 24.h),

            /// ===== TASK LIST =====
            _sectionTitle('Your Requests'),

            Expanded(
              child: filteredTasks.isEmpty
                  ? const Center(child: Text('No tasks found'))
                  : ListView.separated(
                itemCount: filteredTasks.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  final status = task['status'];

                  return Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// TITLE + STATUS
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                task['title'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(status, cs).withOpacity(.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: statusColor(status, cs),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 6.h),

                        Text(
                          'Assigned to: ${task['manager']}',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),

                        SizedBox(height: 8.h),

                        /// PROGRESS BAR
                        LinearProgressIndicator(
                          value: task['progress'],
                          backgroundColor: cs.outline.withOpacity(.3),
                          valueColor: AlwaysStoppedAnimation(
                            statusColor(status, cs),
                          ),
                        ),

                        SizedBox(height: 6.h),

                        Text(
                          'Submitted on: ${DateFormat.yMMMd().format(task['date'])}',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= SMALL WIDGETS =================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _dateBox(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          date == null ? 'Select date' : DateFormat.yMMMd().format(date),
        ),
      ),
    );
  }
}