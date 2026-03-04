import '../sourcesResponse/SideMenu.dart';

class ChangeMenuResponse {
  ChangeMenuResponse({this.sideMenu});

  ChangeMenuResponse.fromJson(dynamic json) {
    if (json['sideMenu'] != null) {
      sideMenu = [];
      json['sideMenu'].forEach((v) => sideMenu!.add(SideMenu.fromJson(v)));
    }
  }

  List<SideMenu>? sideMenu;

  Map<String, dynamic> toJson() {
    return {
      'sideMenu': sideMenu?.map((e) => e.toJson()).toList(),
    };
  }
}