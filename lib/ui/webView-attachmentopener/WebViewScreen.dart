import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({super.key, required this.url, required this.title});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();

    final fixedUrl = _effectiveUrl(widget.url);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => setState(() => _progress = p),
          onWebResourceError: (err) {
            setState(() => _error = "${err.errorCode}: ${err.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse(fixedUrl));
  }

  // ✅ If PDF, open with Google viewer (works in WebView)
  String _effectiveUrl(String url) {
    final lower = url.toLowerCase();
    if (lower.endsWith(".pdf")) {
      return "https://docs.google.com/gview?embedded=true&url=${Uri.encodeComponent(url)}";
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),

            if (_progress < 100 && _error == null)
              LinearProgressIndicator(value: _progress / 100),

            if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "Failed to open\n\n$_error",
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}