

import '../sourcesResponse/TableCateg.dart';
import 'empDataResponse.dart';

class DashboardResponse {
  DashboardResponse({this.empData, this.tableCateg});

  DashboardResponse.fromJson(dynamic json) {
    if (json['empData'] != null) {
      empData = [];
      json['empData'].forEach((v) => empData!.add(EmpData.fromJson(v)));
    }
    if (json['TableCateg'] != null) {
      tableCateg = [];
      json['TableCateg'].forEach((v) => tableCateg!.add(TableCateg.fromJson(v)));
    }
  }

  List<EmpData>? empData;
  List<TableCateg>? tableCateg;

  Map<String, dynamic> toJson() {
    return {
      'empData': empData?.map((e) => e.toJson()).toList(),
      'TableCateg': tableCateg?.map((e) => e.toJson()).toList(),
    };
  }
}