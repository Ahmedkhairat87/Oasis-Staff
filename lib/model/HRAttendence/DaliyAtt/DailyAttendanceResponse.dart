import 'EmpAtt.dart';

class DailyAttendanceResponse {
  DailyAttendanceResponse({
      this.empATT,});

  DailyAttendanceResponse.fromJson(dynamic json) {
    if (json['empATT'] != null) {
      empATT = [];
      json['empATT'].forEach((v) {
        empATT?.add(EmpAtt.fromJson(v));
      });
    }
  }
  List<EmpAtt>? empATT;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (empATT != null) {
      map['empATT'] = empATT?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}