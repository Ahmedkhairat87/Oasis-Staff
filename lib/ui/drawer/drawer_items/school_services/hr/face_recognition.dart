import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FaceRecognitionRegistration extends StatefulWidget {
  static const String routeName = "FaceRecognitionRegistration";

  const FaceRecognitionRegistration({super.key});

  @override
  State<FaceRecognitionRegistration> createState() =>
      _FaceRecognitionRegistrationState();
}

class _FaceRecognitionRegistrationState
    extends State<FaceRecognitionRegistration> {

  /// ===== This will later come from API =====
  final String employeeCode = "A-22110";

  /// ===== WebView Controller =====
  late final WebViewController controller;

  bool showWebView = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse("http://41.33.170.228/vlRegister/"));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Submit Your Photo for Face Recognition"),
        backgroundColor: cs.primary,
      ),

      /// ================= SWITCH VIEW =================
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: showWebView ? _buildWebView() : _buildInstructions(),
      ),
    );
  }

  /// ======================================================
  /// ================= INSTRUCTIONS VIEW ===================
  /// ======================================================
  Widget _buildInstructions() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// ===== DESCRIPTION =====
          Text(
            "As part of our new Face Recognition Sign-In System, "
                "all staff members are required to upload their photo "
                "to complete the registration process. This will allow "
                "you to sign in securely and conveniently using the new devices.",
            style: TextStyle(fontSize: 15.sp),
          ),

          SizedBox(height: 25.h),

          /// ===== STEP 1 =====
          _stepTitle("Step 1"),
          SizedBox(height: 6.h),

          ElevatedButton.icon(
            icon: const Icon(Icons.link),
            label: const Text("Open Registration Link"),
            onPressed: () {
              setState(() => showWebView = true);
            },
          ),

          SizedBox(height: 20.h),

          /// ===== STEP 2 =====
          _stepTitle("Step 2"),
          _stepText("Enter your Employee Code:"),
          SizedBox(height: 6.h),

          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.primary),
            ),
            child: Text(
              employeeCode,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(height: 20.h),

          /// ===== STEP 3 =====
          _stepTitle("Step 3"),
          _bullet("Face visible and well-lit"),
          _bullet("No sunglasses, hats, or masks"),
          _bullet("Neutral background preferred"),

          SizedBox(height: 20.h),

          /// ===== STEP 4 =====
          _stepTitle("Step 4"),
          _stepText("Confirm your submission"),

          SizedBox(height: 30.h),

          /// ===== FOOTER =====
          Divider(),

          SizedBox(height: 10.h),

          Text(
            "⚠️ Deadline: Please submit your photo to ensure your access "
                "to the Face Recognition Sign-In devices.",
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.redAccent,
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            "For assistance, please contact Human Resources or the IT Department.",
            style: TextStyle(fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  /// ======================================================
  /// ================= WEBVIEW ============================
  /// ======================================================
  Widget _buildWebView() {
    return Column(
      children: [

        /// ===== BACK BUTTON =====
        Container(
          color: Theme.of(context).colorScheme.primary,
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    setState(() => showWebView = false);
                  },
                ),
                const Text(
                  "Registration Portal",
                  style: TextStyle(color: Colors.white),
                )
              ],
            ),
          ),
        ),

        Expanded(
          child: WebViewWidget(controller: controller),
        ),
      ],
    );
  }

  /// ======================================================
  /// ================= HELPERS ============================
  /// ======================================================

  Widget _stepTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _stepText(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 15.sp),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 8.w, top: 4.h),
      child: Row(
        children: [
          const Text("• "),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}