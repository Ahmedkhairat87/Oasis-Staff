import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnnualOrder extends StatefulWidget {
  static const String routeName = "AnnualOrder";

  const AnnualOrder({super.key});

  @override
  State<AnnualOrder> createState() => _AnnualOrderState();
}

class _AnnualOrderState extends State<AnnualOrder> {

  /// ===== MOCK API DATA =====
  double totalBudget = 5000;
  double remainingBudget = 5000;

  List<Map<String, dynamic>> items = [
    {"id": 1, "name": "A4 Papers Pack", "price": 250},
    {"id": 2, "name": "Printer Ink", "price": 700},
    {"id": 3, "name": "School ID Ribbons", "price": 350},
    {"id": 4, "name": "Stapler", "price": 120},
    {"id": 5, "name": "Markers Pack", "price": 80},
  ];

  Map<int, int> selectedItems = {};

  /// ===== CALCULATE REMAINING =====
  void updateBudget() {
    double used = 0;

    selectedItems.forEach((id, qty) {
      final item = items.firstWhere((e) => e["id"] == id);
      used += item["price"] * qty;
    });

    remainingBudget = totalBudget - used;
  }

  /// ===== ADD ITEM =====
  void addItem(int id) {
    final item = items.firstWhere((e) => e["id"] == id);
    final price = item["price"];

    if (remainingBudget < price) return;

    setState(() {
      selectedItems[id] = (selectedItems[id] ?? 0) + 1;
      updateBudget();
    });
  }

  /// ===== REMOVE ITEM =====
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

  /// ===== SUBMIT =====
  Future<void> submitOrder() async {

    if (selectedItems.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Order"),
        content: const Text("Confirm submitting annual order?"),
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
        const SnackBar(content: Text("Annual Order Submitted")),
      );

      setState(() {
        selectedItems.clear();
        remainingBudget = totalBudget;
      });
    }
  }

  /// ===== UI =====
  @override
  Widget build(BuildContext context) {

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Annual Order"),
        backgroundColor: cs.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [

            /// ===== BUDGET CARD =====
            _budgetCard(cs),

            SizedBox(height: 16.h),

            /// ===== ITEMS LIST =====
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
                            onPressed: qty == 0
                                ? null
                                : () => removeItem(item["id"]),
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

            SizedBox(height: 10.h),

            ElevatedButton(
              onPressed: submitOrder,
              child: const Text("Submit Order"),
            )
          ],
        ),
      ),
    );
  }

  Widget _budgetCard(ColorScheme cs) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [
            Text("Total Budget: $totalBudget EGP"),
            SizedBox(height: 8.h),
            Text(
              "Remaining: $remainingBudget EGP",
              style: TextStyle(
                color: remainingBudget > 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}