import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/reusable_components/prefsHelper.dart';
import '../../core/services/dashboardServices/sideMenuService.dart' as sideMenuService;
import '../../model/sourcesResponse/TableCateg.dart';
import '../../model/sourcesResponse/SideMenu.dart';
import '../../model/sourcesResponse/Menu.dart';
import '../../model/sourcesResponse/SubMenu.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  // Cache per categoryId
  final Map<num, List<SideMenu>> _sideMenuCache = {};
  final Set<num> _loadingCats = {};
  final Map<num, String> _errorCats = {};

  Future<List<TableCateg>> _loadSavedTableCateg() async {
    final raw = PrefsHelper.getString("tableCateg") ?? "[]";
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .map((e) => TableCateg.fromJson(e as Map<String, dynamic>))
        .cast<TableCateg>()
        .toList();
  }

  String _categTitle(TableCateg c) {
    return (c.categoryDescriptionEn?.trim().isNotEmpty == true)
        ? c.categoryDescriptionEn!.trim()
        : (c.categoryDescriptionAR?.trim().isNotEmpty == true)
        ? c.categoryDescriptionAR!.trim()
        : (c.categoryDescriptionFR ?? "").trim();
  }

  String _menuTitle(Menu? m) {
    return (m?.linkDescriptionEN?.trim().isNotEmpty == true)
        ? m!.linkDescriptionEN!.trim()
        : (m?.linkDescriptionAR?.trim().isNotEmpty == true)
        ? m!.linkDescriptionAR!.trim()
        : (m?.linkDescriptionFR ?? "").trim();
  }

  String _subTitle(SubMenu s) {
    return (s.sublinkDescriptionEN?.trim().isNotEmpty == true)
        ? s.sublinkDescriptionEN!.trim()
        : (s.sublinkDescriptionAr?.trim().isNotEmpty == true)
        ? s.sublinkDescriptionAr!.trim()
        : (s.sublinkDescriptionFR ?? "").trim();
  }

  void _showOverlaySnack(String msg) {
    final overlay = Overlay.of(context, rootOverlay: true);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (ctx) {
        final media = MediaQuery.of(ctx);
        return Positioned(
          left: 16,
          right: 16,
          bottom: media.padding.bottom + 16,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                msg,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  Future<void> _ensureSideMenuLoaded(num categoryId) async {
    if (_sideMenuCache.containsKey(categoryId) || _loadingCats.contains(categoryId)) return;

    setState(() {
      _loadingCats.add(categoryId);
      _errorCats.remove(categoryId);
    });

    try {
      final resp = await sideMenuService.changeMenu(categoryId: categoryId);
      final list = resp.sideMenu ?? [];

      if (!mounted) return;

      if (list.isEmpty) {
        _showOverlaySnack("This menu is not available now");
        setState(() {
          _sideMenuCache[categoryId] = [];
        });
        return;
      }

      setState(() {
        _sideMenuCache[categoryId] = list;
      });
    } catch (e) {
      if (!mounted) return;

      _showOverlaySnack("Failed to load menu");

      setState(() {
        _errorCats[categoryId] = e.toString();
        _sideMenuCache[categoryId] = []; // optional: treat as empty
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _loadingCats.remove(categoryId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      backgroundColor: colorScheme.surface,
      child: Column(
        children: [
          // ================= HEADER (unchanged) =================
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
                    backgroundImage: AssetImage('assets/images/profile_placeholder.png'),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Michael Mitch",
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Lead UI/UX Designer",
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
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

          // ================= LIST (expand/collapse categories) =================
          Expanded(
            child: SafeArea(
              top: false,
              child: FutureBuilder<List<TableCateg>>(
                future: _loadSavedTableCateg(),
                builder: (context, snap) {
                  final list = snap.data ?? [];

                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (list.isEmpty) {
                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.w),
                          child: Text(
                            "No categories found",
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView(
                    padding: EdgeInsets.zero,
                    children: list.map((c) {
                      final categoryId = c.categoryId;
                      if (categoryId == null) return const SizedBox.shrink();

                      final isLoading = _loadingCats.contains(categoryId);
                      final sideMenu = _sideMenuCache[categoryId];

                      return ExpansionTile(
                        leading: Icon(Icons.folder, color: colorScheme.primary),
                        title: Text(
                          _categTitle(c),
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        // ✅ when expanded -> load submenu (no navigation)
                        onExpansionChanged: (expanded) {
                          if (expanded) {
                            _ensureSideMenuLoaded(categoryId);
                          }
                        },
                        childrenPadding: EdgeInsets.only(left: 16.w),
                        children: [
                          if (isLoading)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: const Center(child: CircularProgressIndicator()),
                            )
                          // else if (errorText != null)
                          //   Padding(
                          //     padding: EdgeInsets.only(left: 16.w, bottom: 12.h, right: 16.w),
                          //     child: Text(
                          //       "Failed to load sub menu",
                          //       style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          //         color: Colors.redAccent,
                          //       ),
                          //     ),
                          //   )
                          else if (sideMenu == null)
                            // not expanded yet OR just expanded and not fetched (very fast case)
                              const SizedBox.shrink()
                            // else if (sideMenu.isEmpty)
                            //     Padding(
                            //       padding: EdgeInsets.only(left: 16.w, bottom: 12.h),
                            //       child: Text(
                            //         "No items",
                            //         style: Theme.of(context).textTheme.displayMedium,
                            //       ),
                            //     )
                              else
                                ..._buildSideMenuChildren(context, sideMenu),
                        ],
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSideMenuChildren(BuildContext context, List<SideMenu> sideMenu) {
    final colorScheme = Theme.of(context).colorScheme;

    // sideMenu -> Menu -> SubMenu (second level expansion)
    return sideMenu.map((sm) {
      final menu = sm.menu;
      final subs = menu?.subMenu ?? [];

      return ExpansionTile(
        title: Text(
          _menuTitle(menu),
          style: Theme.of(context).textTheme.displayMedium,
        ),
        childrenPadding: EdgeInsets.only(left: 16.w),
        children: subs.isEmpty
            ? [
          Padding(
            padding: EdgeInsets.only(left: 16.w, bottom: 12.h),
            child: Text(
              "No items",
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
        ]
            : subs.map((s) {
          return ListTile(
            leading: Icon(Icons.chevron_right, size: 20, color: colorScheme.primary),
            title: Text(
              _subTitle(s),
              style: Theme.of(context).textTheme.displayMedium,
            ),
            subtitle: (s.navForm ?? "").isEmpty
                ? null
                : Text(
              s.navForm ?? "",
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            onTap: () {
              // ✅ No navigation forced.
              // Here you can implement:
              // - WebView open using pageurlEN/AR/FR
              // - Or mapping navForm/storyBoard to a route
            },
          );
        }).toList(),
      );
    }).toList();
  }
}