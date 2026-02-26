import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class EquipmentPermission extends StatefulWidget {
  static const String routeName = "EquipmentPermission";

  const EquipmentPermission({super.key});

  @override
  State<EquipmentPermission> createState() => _EquipmentPermissionState();
}

class _EquipmentPermissionState extends State<EquipmentPermission> {
  final _formKey = GlobalKey<FormState>();

  /// ===== FORM STATE =====
  String location = "National";
  DateTime? selectedDate;
  String permissionType = "Out";

  final TextEditingController forWhomCtrl = TextEditingController();
  final TextEditingController equipmentDescCtrl = TextEditingController();
  final TextEditingController destinationCtrl = TextEditingController();
  final TextEditingController reasonCtrl = TextEditingController();
  final TextEditingController quantityCtrl = TextEditingController();

  /// ===== MOCK HISTORY (API) =====
  final List<EquipmentPermissionHistory> history = [
    EquipmentPermissionHistory(
      date: DateTime.now().subtract(const Duration(days: 2)),
      location: "National",
      equipment: "Projector",
      quantity: 1,
      permissionType: "Out & In",
      status: "Approved",
    ),
    EquipmentPermissionHistory(
      date: DateTime.now().subtract(const Duration(days: 10)),
      location: "International PYP-MYP-DP",
      equipment: "Laptop",
      quantity: 2,
      permissionType: "Out",
      status: "Pending",
    ),
  ];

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

  /// ===== SUBMIT =====
  Future<void> submit() async {
    if (!_formKey.currentState!.validate() || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all required fields")),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Equipment Permission"),
        content: const Text(
            "Are you sure you want to submit this equipment permission?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Submit")),
        ],
      ),
    );

    if (confirm == true) {
      /// TODO: SEND TO API

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission submitted successfully")),
      );

      _clearForm();
    }
  }

  void _clearForm() {
    setState(() {
      selectedDate = null;
      location = "National";
      permissionType = "Out";
      forWhomCtrl.clear();
      equipmentDescCtrl.clear();
      destinationCtrl.clear();
      reasonCtrl.clear();
      quantityCtrl.clear();
    });
  }

  /// ===== UI =====
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Equipment Permission"),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ===== FORM =====
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Permission Details"),

                  DropdownButtonFormField(
                    initialValue: location,
                    decoration:
                    const InputDecoration(labelText: "Location"),
                    items: const [
                      DropdownMenuItem(
                          value: "International Maternale",
                          child: Text("International Maternale")),
                      DropdownMenuItem(
                          value: "International PYP-MYP-DP",
                          child: Text("International PYP-MYP-DP")),
                      DropdownMenuItem(
                          value: "National", child: Text("National")),
                    ],
                    onChanged: (v) => setState(() => location = v!),
                  ),

                  SizedBox(height: 12.h),

                  InkWell(
                    onTap: pickDate,
                    child: InputDecorator(
                      decoration:
                      const InputDecoration(labelText: "Permission Date"),
                      child: Text(
                        selectedDate == null
                            ? "Tap to select date"
                            : DateFormat.yMMMd().format(selectedDate!),
                      ),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  TextFormField(
                    controller: forWhomCtrl,
                    decoration: const InputDecoration(
                        labelText: "Permission For (Employee / Company)"),
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),

                  SizedBox(height: 12.h),

                  TextFormField(
                    controller: equipmentDescCtrl,
                    decoration: const InputDecoration(
                        labelText: "Equipment Description"),
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),

                  SizedBox(height: 12.h),

                  TextFormField(
                    controller: destinationCtrl,
                    decoration:
                    const InputDecoration(labelText: "Destination"),
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),

                  SizedBox(height: 12.h),

                  TextFormField(
                    controller: reasonCtrl,
                    decoration: const InputDecoration(labelText: "Reason"),
                    maxLines: 2,
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),

                  SizedBox(height: 12.h),

                  TextFormField(
                    controller: quantityCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: "Quantity"),
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),

                  SizedBox(height: 12.h),

                  DropdownButtonFormField(
                    initialValue: permissionType,
                    decoration:
                    const InputDecoration(labelText: "Permission Type"),
                    items: const [
                      DropdownMenuItem(value: "Out", child: Text("Out")),
                      DropdownMenuItem(value: "Out & In", child: Text("Out & In")),
                      DropdownMenuItem(value: "In", child: Text("In")),
                      DropdownMenuItem(value: "In & Out", child: Text("In & Out")),
                    ],
                    onChanged: (v) => setState(() => permissionType = v!),
                  ),

                  SizedBox(height: 20.h),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submit,
                      child: const Text("Submit Permission"),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30.h),

            /// ===== HISTORY =====
            _sectionTitle("Previous Permissions"),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240.w,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 1.2,
              ),
              itemBuilder: (_, index) =>
                  _historyCard(history[index]),
            ),
          ],
        ),
      ),
    );
  }

  /// ===== HISTORY CARD =====
  Widget _historyCard(EquipmentPermissionHistory item) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(8.r), // 👈 slightly smaller
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// TITLE
                Text(
                  item.equipment,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                SizedBox(height: 2.h),

                Text(
                  "Qty: ${item.quantity}",
                  style: const TextStyle(fontSize: 11),
                ),

                Text(
                  item.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withOpacity(.6),
                  ),
                ),

                SizedBox(height: 4.h),

                /// CHIP (compact)
                SizedBox(
                  height: 26, // 👈 hard limit
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    label: Text(
                      item.permissionType,
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: cs.primary.withOpacity(.15),
                  ),
                ),

                const Spacer(),

                Text(
                  DateFormat.yMMMd().format(item.date),
                  style: const TextStyle(fontSize: 10),
                ),

                Text(
                  item.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: item.status == "Approved"
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// ===== MODEL =====
class EquipmentPermissionHistory {
  final DateTime date;
  final String location;
  final String equipment;
  final int quantity;
  final String permissionType;
  final String status;

  EquipmentPermissionHistory({
    required this.date,
    required this.location,
    required this.equipment,
    required this.quantity,
    required this.permissionType,
    required this.status,
  });
}