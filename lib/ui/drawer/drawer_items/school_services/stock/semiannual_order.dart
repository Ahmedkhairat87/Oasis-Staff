import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SemiannualOrder extends StatefulWidget {
  static const String routeName = "SemiannualOrder";

  const SemiannualOrder({super.key});

  @override
  State<SemiannualOrder> createState() => _SemiannualOrderState();
}

class _SemiannualOrderState extends State<SemiannualOrder> {

  /// ===== Remaining From Annual =====
  double remainingQuotaFromAnnual = 2200;
  double remainingBudget = 2200;

  List<Map<String, dynamic>> items = [
    {"id": 1, "name": "A4 Papers Pack", "price": 250},
    {"id": 2, "name": "Printer Ink", "price": 700},
    {"id": 3, "name": "School ID Ribbons", "price": 350},
  ];

  Map<int, int> selectedItems = {};

  void updateBudget() {
    double used = 0;

    selectedItems.forEach((id, qty) {
      final item = items.firstWhere((e) => e["id"] == id);
      used += item["price"] * qty;
    });

    remainingBudget = remainingQuotaFromAnnual - used;
  }

  void addItem(int id) {
    final item = items.firstWhere((e) => e["id"] == id);

    if (remainingBudget < item["price"]) return;

    setState(() {
      selectedItems[id] = (selectedItems[id] ?? 0) + 1;
      updateBudget();
    });
  }

  void removeItem(int id) {
    if (!selectedItems.containsKey(id)) return;

    setState(() {
      if (selectedItems[id]! > 1) {
        selectedItems[id] = selectedItems[id]! - 1;
      } else {
        selectedItems.remove(id);
      }
      updateBudget();
    });
  }

  Future<void> submitOrder() async {

    if (selectedItems.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Order"),
        content: const Text("Confirm submitting semiannual order?"),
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
        const SnackBar(content: Text("Semiannual Order Submitted")),
      );

      setState(() {
        selectedItems.clear();
        remainingBudget = remainingQuotaFromAnnual;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Semiannual Order"),
        backgroundColor: cs.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [

            /// ===== REMAINING QUOTA CARD =====
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  children: [
                    const Text("Remaining From Annual Quota"),
                    SizedBox(height: 8.h),
                    Text(
                      "$remainingBudget EGP",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),

            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, index) {

                  final item = items[index];
                  final qty = selectedItems[item["id"]] ?? 0;

                  return Card(
                    child: ListTile(
                      title: Text(item["name"]),
                      subtitle: Text("${item["price"]} EGP"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle),
                            onPressed:
                            qty == 0 ? null : () => removeItem(item["id"]),
                          ),
                          Text(qty.toString()),
                          IconButton(
                            icon: const Icon(Icons.add_circle),
                            onPressed: () => addItem(item["id"]),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            ElevatedButton(
              onPressed: submitOrder,
              child: const Text("Submit Order"),
            )
          ],
        ),
      ),
    );
  }
}