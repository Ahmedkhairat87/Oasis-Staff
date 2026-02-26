import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SchoolIps extends StatefulWidget {
  static const String routeName = "SchoolIps";

  const SchoolIps({super.key});

  @override
  State<SchoolIps> createState() => _SchoolIpsState();
}

class _SchoolIpsState extends State<SchoolIps> {
  /// ================= LOCATION =================
  String location = "National Campus";

  /// ================= RANGE INPUT =================
  final TextEditingController rangeController = TextEditingController();

  /// ================= STATIC IP INPUT =================
  final TextEditingController staticIpController = TextEditingController();
  final TextEditingController staticUsageController = TextEditingController();

  /// ================= DATA =================
  final List<IpRangeModel> ipRanges = [];
  final List<StaticIpModel> staticIps = [];

  /// ================= HELPERS =================
  void addRange() {
    if (rangeController.text.isEmpty) return;

    final base = rangeController.text.trim();
    final parts = base.split('.');
    if (parts.length != 4) return;

    final prefix = "${parts[0]}.${parts[1]}.${parts[2]}";

    final ips = List.generate(
      255,
          (i) => IpModel(ip: "$prefix.${i + 1}"),
    );

    setState(() {
      ipRanges.add(
        IpRangeModel(
          location: location,
          baseRange: base,
          ips: ips,
        ),
      );
      rangeController.clear();
    });
  }

  void addStaticIp() {
    if (staticIpController.text.isEmpty) return;

    setState(() {
      staticIps.add(
        StaticIpModel(
          ip: staticIpController.text,
          location: location,
          usage: staticUsageController.text,
        ),
      );
      staticIpController.clear();
      staticUsageController.clear();
    });
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("School IP Management"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section("Location"),
            DropdownButtonFormField(
              initialValue: location,
              items: const [
                DropdownMenuItem(
                    value: "National Campus",
                    child: Text("National Campus")),
                DropdownMenuItem(
                    value: "International Campus",
                    child: Text("International Campus")),
              ],
              onChanged: (v) => setState(() => location = v!),
            ),

            SizedBox(height: 20.h),

            /// ================= RANGE =================
            _section("Register IP Range"),
            TextField(
              controller: rangeController,
              decoration:
              const InputDecoration(hintText: "Example: 197.1.1.1"),
            ),
            SizedBox(height: 10.h),
            ElevatedButton(onPressed: addRange, child: const Text("Add Range")),

            SizedBox(height: 30.h),

            /// ================= STATIC IP =================
            _section("Register Static IP"),
            TextField(
              controller: staticIpController,
              decoration: const InputDecoration(hintText: "Static IP"),
            ),
            SizedBox(height: 8.h),
            TextField(
              controller: staticUsageController,
              decoration:
              const InputDecoration(hintText: "Used For (optional)"),
            ),
            SizedBox(height: 10.h),
            ElevatedButton(
                onPressed: addStaticIp, child: const Text("Add Static IP")),

            SizedBox(height: 30.h),

            /// ================= STATISTICS =================
            _section("Statistics"),
            _statsCard(),

            SizedBox(height: 30.h),

            /// ================= RANGES LIST =================
            _section("Registered IP Ranges"),
            ...ipRanges.map(_rangeCard),

            SizedBox(height: 30.h),

            /// ================= STATIC IPS =================
            _section("Static IPs"),
            ...staticIps.map(_staticCard),
          ],
        ),
      ),
    );
  }

  /// ================= RANGE CARD =================
  Widget _rangeCard(IpRangeModel range) {
    final used = range.ips.where((e) => e.isUsed).length;
    final available = range.ips.length - used;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      child: ExpansionTile(
        title: Text("${range.baseRange} (${range.location})"),
        subtitle: Text("Used: $used | Available: $available"),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => setState(() => ipRanges.remove(range)),
        ),
        children: range.ips.map((ip) => _ipRow(ip)).toList(),
      ),
    );
  }

  Widget _ipRow(IpModel ip) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      child: Row(
        children: [
          Expanded(child: Text(ip.ip)),
          Switch(
            value: ip.isUsed,
            onChanged: (v) => setState(() => ip.isUsed = v),
          ),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(hintText: "Usage"),
              onChanged: (v) => ip.usage = v,
            ),
          ),
        ],
      ),
    );
  }

  /// ================= STATIC CARD =================
  Widget _staticCard(StaticIpModel ip) {
    return Card(
      child: ListTile(
        title: Text(ip.ip),
        subtitle: Text("${ip.location} — ${ip.usage ?? 'Available'}"),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => setState(() => staticIps.remove(ip)),
        ),
      ),
    );
  }

  /// ================= STATS =================
  Widget _statsCard() {
    final totalRangeIps =
    ipRanges.fold<int>(0, (sum, r) => sum + r.ips.length);
    final usedRangeIps = ipRanges.fold<int>(
        0, (sum, r) => sum + r.ips.where((e) => e.isUsed).length);

    final usedStatic =
        staticIps.where((e) => e.usage != null && e.usage!.isNotEmpty).length;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Range IPs: $totalRangeIps"),
            Text("Used: $usedRangeIps"),
            Text("Available: ${totalRangeIps - usedRangeIps}"),
            const Divider(),
            Text("Static IPs: ${staticIps.length}"),
            Text("Used: $usedStatic"),
            Text("Available: ${staticIps.length - usedStatic}"),
          ],
        ),
      ),
    );
  }

  Widget _section(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(text,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
    );
  }
}

/// ================= MODELS =================
class IpRangeModel {
  final String location;
  final String baseRange;
  final List<IpModel> ips;

  IpRangeModel({
    required this.location,
    required this.baseRange,
    required this.ips,
  });
}

class IpModel {
  final String ip;
  bool isUsed;
  String? usage;

  IpModel({
    required this.ip,
    this.isUsed = false,
    this.usage,
  });
}

class StaticIpModel {
  final String ip;
  final String location;
  String? usage;

  StaticIpModel({
    required this.ip,
    required this.location,
    this.usage,
  });
}