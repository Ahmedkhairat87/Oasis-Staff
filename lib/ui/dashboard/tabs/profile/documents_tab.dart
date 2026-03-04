import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/URL-Helper.dart';
import '../../../../model/dashboardData/tabs/profileTab/EmpPapersDt.dart';
import '../../../../model/dashboardData/tabs/profileTab/EmpRenewalPapersDt.dart';
import '../../../webView-attachmentopener/WebViewScreen.dart';

class DocumentsTab extends StatelessWidget {
  final List<EmpPapersDt> empPapers;
  final List<EmpRenewalPapersDt> renewalPapers;

  const DocumentsTab({
    super.key,
    required this.empPapers,
    required this.renewalPapers,
  });

  static const String _base = "https://staff.oasisdemaadi.com/";

  String _buildUrl(String? path) {
    if (path == null) return "";
    final p = path.trim();
    if (p.isEmpty) return "";

    // normalize slashes
    final normalized = p.replaceAll('\\', '/');

    // if full url already
    if (normalized.startsWith("http://") || normalized.startsWith("https://")) {
      return normalized;
    }

    final clean = normalized.startsWith("/") ? normalized.substring(1) : normalized;
    return "$_base$clean";
  }

  IconData _iconForFile(String? nameOrPath) {
    final s = (nameOrPath ?? "").toLowerCase();
    if (s.endsWith(".pdf")) return Icons.picture_as_pdf;
    if (s.endsWith(".jpg") || s.endsWith(".jpeg") || s.endsWith(".png")) return Icons.image;
    if (s.endsWith(".doc") || s.endsWith(".docx")) return Icons.description;
    return Icons.insert_drive_file;
  }

  @override
  Widget build(BuildContext context) {
    final items = <_DocItem>[];

    // ✅ API: empPapersDT
    for (final d in empPapers) {
      final title = (d.paperDescEN ?? "Document").trim();
      final url = buildDocUrl(d.attachedfile2 ?? d.attachedfile);
      items.add(_DocItem(title: title, url: url, fileName: d.attachedfile ?? ""));
    }

    // ✅ API: empRenewalPapersDT (NO file path in response)
    // Your response contains only PaperDescAR + dates, so we can show it but disable click,
    // until backend provides a downloadable path.
    for (final r in renewalPapers) {
      final title = (r.paperDescAR ?? "Renewal Paper").trim();
      items.add(_DocItem(title: title, url: "", fileName: ""));
    }

    if (items.isEmpty) {
      return const Center(child: Text("No documents"));
    }

    return ListView.separated(
      padding: EdgeInsets.all(12.r),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(height: 16.h),
      itemBuilder: (context, i) {
        final item = items[i];
        final icon = _iconForFile(item.fileName);

        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          leading: Icon(
            icon,
            color: icon == Icons.picture_as_pdf ? Colors.red : Theme.of(context).colorScheme.primary,
          ),
          title: Text(item.title),
          subtitle: item.url.isEmpty
              ? const Text("No file available")
              : Text(
            item.url,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Icon(
            item.url.isEmpty ? Icons.block : Icons.open_in_new,
            color: item.url.isEmpty ? Colors.grey : null,
          ),
          enabled: item.url.isNotEmpty,
          onTap: item.url.isEmpty
              ? () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("This document is not available now")),
            );
          }
              : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WebViewScreen(url: item.url, title: item.title),
              ),
            );
          },
        );
      },
    );
  }
}

class _DocItem {
  final String title;
  final String url;
  final String fileName;

  _DocItem({
    required this.title,
    required this.url,
    required this.fileName,
  });
}