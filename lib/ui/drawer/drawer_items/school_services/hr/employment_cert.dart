import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CertificateOfEmployment extends StatefulWidget {
  static const String routeName = "CertificateOfEmployment";

  const CertificateOfEmployment({super.key});

  @override
  State<CertificateOfEmployment> createState() =>
      _CertificateOfEmploymentState();
}

class _CertificateOfEmploymentState extends State<CertificateOfEmployment> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController purposeController = TextEditingController();
  final TextEditingController commentsController = TextEditingController();

  bool includeSalary = false;

  @override
  void dispose() {
    purposeController.dispose();
    commentsController.dispose();
    super.dispose();
  }

  /// ================= SUBMIT =================
  Future<void> submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Submit Request"),
        content: const Text(
            "Are you sure you want to request the certificate of employment?"),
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
      /// TODO → Connect To API Here

      clearForm();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request submitted successfully")),
      );
    }
  }

  /// ================= CLEAR =================
  void clearForm() {
    setState(() {
      purposeController.clear();
      commentsController.clear();
      includeSalary = false;
    });
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Certificate of Employment Request"),
        backgroundColor: cs.primary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ===== PURPOSE =====
              _sectionTitle("Purpose of Certificate"),

              TextFormField(
                controller: purposeController,
                validator: (value) =>
                value == null || value.isEmpty
                    ? "Please specify the purpose"
                    : null,
                decoration: const InputDecoration(
                  hintText: "Example: Bank, Embassy, Loan, etc...",
                ),
              ),

              SizedBox(height: 24.h),

              /// ===== SALARY OPTION =====
              _sectionTitle("Include Salary Details"),

              SwitchListTile(
                value: includeSalary,
                onChanged: (value) {
                  setState(() => includeSalary = value);
                },
                title: const Text("Include Salary in Certificate"),
                activeThumbColor: cs.primary,
              ),

              SizedBox(height: 24.h),

              /// ===== COMMENTS =====
              _sectionTitle("Additional Comments (Optional)"),

              TextFormField(
                controller: commentsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: "Enter any extra notes if needed...",
                ),
              ),

              SizedBox(height: 32.h),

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
}