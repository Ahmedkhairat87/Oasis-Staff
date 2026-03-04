import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/colors_manager.dart';
import '../../../../core/services/dashboardServices/tabsService.dart';
import '../../../../core/strings_manager.dart';
import '../../../../model/dashboardData/tabs/profileTab/ProfileResponse.dart';
import 'personal.dart';
import 'professional_tab.dart';
import 'documents_tab.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late Future<ProfileResponse> _future;

  @override
  void initState() {
    super.initState();
    _future = ProfileService.getProfileData();
  }

  List<Tab> _tabs() => [
    Tab(text: StringsManager.personal.tr()),
    Tab(text: StringsManager.professional.tr()),
    Tab(text: StringsManager.documents.tr()),
  ];

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();

    return FutureBuilder<ProfileResponse>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Text("Failed to load profile: ${snap.error}"),
          );
        }

        final data = snap.data!;
        final profile = (data.profile != null && data.profile!.isNotEmpty)
            ? data.profile!.first
            : null;

        return DefaultTabController(
          length: tabs.length,
          child: Column(
            children: [
              // ✅ نفس تصميم الـ TabBar بتاعك
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: ColorsManager.lightBackGround,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ColorsManager.borderColor),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: ColorsManager.lightPrimaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: ColorsManager.lightOnPrimaryColor,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
                  tabs: tabs,
                ),
              ),

              Expanded(
                child: TabBarView(
                  children: [
                    PersonalTab(profile: profile),
                    ProfessionalTab(profile: profile),
                    DocumentsTab(
                      empPapers: data.empPapersDT ?? [],
                      renewalPapers: data.empRenewalPapersDT ?? [],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}