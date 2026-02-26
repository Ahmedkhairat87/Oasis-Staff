import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'reserved.dart';

// Department
import 'drawer_items/department/school_ips.dart';

// Stock
import 'drawer_items/school_services/stock/annual_order.dart';
import 'drawer_items/school_services/stock/semiannual_order.dart';

// Service
import 'drawer_items/school_services/service/daily_service.dart';
import 'drawer_items/school_services/service/follow_up.dart';

// Marketing
import 'drawer_items/school_services/marketing/photographer.dart';
import 'drawer_items/school_services/marketing/design.dart';

// HR
import 'drawer_items/school_services/hr/face_recognition.dart';
import 'drawer_items/school_services/hr/permission.dart';
import 'drawer_items/school_services/hr/employment_cert.dart';

// Security
import 'drawer_items/school_services/security/new_appointment.dart';
import 'drawer_items/school_services/security/daily_appointment.dart';
import 'drawer_items/school_services/security/history_modification.dart';
import 'drawer_items/school_services/security/student_permission.dart';
import 'drawer_items/school_services/security/student_permission_follow_up.dart';
import 'drawer_items/school_services/security/equipment_permission.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      backgroundColor: colorScheme.surface,
      child: Column(
        children: [
          // ================= HEADER =================
          Container(
            height: 160.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Center(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundImage: AssetImage(
                      'assets/images/profile_placeholder.png',
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Michael Mitch",
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Lead UI/UX Designer",
                          style: Theme.of(
                            context,
                          ).textTheme.displayMedium?.copyWith(
                            color: colorScheme.onPrimary.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 8.h),

          // ================= LIST =================
          Expanded(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // ================= Department =================
                  _section(
                    context,
                    title: "Department",
                    icon: Icons.apartment_rounded,
                    children: [
                      _item(
                        context,
                        "School IPs",
                        Icons.lan,
                        SchoolIps.routeName,
                      ),
                    ],
                  ),

                  // ================= School Services =================
                  _section(
                    context,
                    title: "School Services",
                    icon: Icons.school_rounded,
                    children: [
                      // Stock
                      _subSection(
                        context,
                        title: "Stock Department",
                        children: [
                          _item(
                            context,
                            "Annual Order",
                            Icons.inventory,
                            AnnualOrder.routeName,
                          ),
                          _item(
                            context,
                            "Semiannual Order",
                            Icons.inventory_2,
                            SemiannualOrder.routeName,
                          ),
                        ],
                      ),

                      // Service
                      _subSection(
                        context,
                        title: "Service Request",
                        children: [
                          _item(
                            context,
                            "Daily Service Order",
                            Icons.build,
                            DailyService.routeName,
                          ),
                          _item(
                            context,
                            "Follow-up Orders",
                            Icons.update,
                            ServiceFollowUp.routeName,
                          ),
                        ],
                      ),

                      // Marketing
                      _subSection(
                        context,
                        title: "Marketing Request",
                        children: [
                          _item(
                            context,
                            "Video / Photo",
                            Icons.videocam,
                            PhotographerRequest.routeName,
                          ),
                          _item(
                            context,
                            "Graphic Design",
                            Icons.design_services,
                            GraphicDesignRequest.routeName,
                          ),
                        ],
                      ),

                      // HR
                      _subSection(
                        context,
                        title: "Human Resources",
                        children: [
                          _item(
                            context,
                            "Face Recognition",
                            Icons.face,
                            FaceRecognitionRegistration.routeName,
                          ),
                          _item(
                            context,
                            "Permissions",
                            Icons.badge,
                            Permissions.routeName,
                          ),
                          _item(
                            context,
                            "Certificate of Employment",
                            Icons.description,
                            CertificateOfEmployment.routeName,
                          ),
                        ],
                      ),

                      // Security (MOVED HERE ✅)
                      _subSection(
                        context,
                        title: "Security Requests",
                        children: [
                          _item(
                            context,
                            "New Appointment",
                            Icons.add_circle,
                            NewAppointment.routeName,
                          ),
                          _item(
                            context,
                            "Daily Appointments",
                            Icons.groups,
                            DailyAppointment.routeName,
                          ),
                          _item(
                            context,
                            "History & Modification",
                            Icons.history,
                            SecurityHistoryAndModifications.routeName,
                          ),
                          _item(
                            context,
                            "Student Permission",
                            Icons.school,
                            StudentPermission.routeName,
                          ),
                          _item(
                            context,
                            "Student Permission Follow-up",
                            Icons.follow_the_signs,
                            StudentPermissionFollowUp.routeName,
                          ),
                          _item(
                            context,
                            "Equipment Permission",
                            Icons.devices,
                            EquipmentPermission.routeName,
                          ),
                        ],
                      ),

                      _item(
                        context,
                        "Reserved",
                        Icons.more_horiz,
                        Reserved.routeName,
                      ),
                    ],
                  ),

                  // ================= Future Module =================
                  _section(
                    context,
                    title: "Future Module",
                    icon: Icons.extension,
                    children: [
                      _item(
                        context,
                        "Reserved",
                        Icons.more_horiz,
                        Reserved.routeName,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= HELPERS =================

  Widget _section(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return ExpansionTile(
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(title, style: Theme.of(context).textTheme.labelMedium),
      childrenPadding: EdgeInsets.only(left: 16.w),
      children: children,
    );
  }

  Widget _subSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return ExpansionTile(
      title: Text(title, style: Theme.of(context).textTheme.displayMedium),
      childrenPadding: EdgeInsets.only(left: 16.w),
      children: children,
    );
  }

  Widget _item(
    BuildContext context,
    String title,
    IconData icon,
    String? route,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, size: 20, color: colorScheme.primary),
      title: Text(title, style: Theme.of(context).textTheme.displayMedium),
      onTap: () {
        Navigator.pop(context);

        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (route != null && currentRoute != route) {
          Navigator.of(context).pushNamed(route);
        }
      },
    );
  }
}
