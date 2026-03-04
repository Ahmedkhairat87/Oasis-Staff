import '../HRAttModels/HRMonths.dart';
import 'EmpAtt.dart';

class AttMonths {
  AttMonths({
      this.hRMonths, 
      this.empATT,});

  AttMonths.fromJson(dynamic json) {
    if (json['HRMonths'] != null) {
      hRMonths = [];
      json['HRMonths'].forEach((v) {
        hRMonths?.add(HrMonths.fromJson(v));
      });
    }
    if (json['empATT'] != null) {
      empATT = [];
      json['empATT'].forEach((v) {
        empATT?.add(EmpAtt.fromJson(v));
      });
    }
  }
  List<HrMonths>? hRMonths;
  List<EmpAtt>? empATT;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (hRMonths != null) {
      map['HRMonths'] = hRMonths?.map((v) => v.toJson()).toList();
    }
    if (empATT != null) {
      map['empATT'] = empATT?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}