import 'Profile.dart';
import 'EmpPapersDt.dart';
import 'EmpRenewalPapersDt.dart';

class ProfileResponse {
  ProfileResponse({
      this.profile, 
      this.empPapersDT, 
      this.empRenewalPapersDT,});

  ProfileResponse.fromJson(dynamic json) {
    if (json['Profile'] != null) {
      profile = [];
      json['Profile'].forEach((v) {
        profile?.add(Profile.fromJson(v));
      });
    }
    if (json['empPapersDT'] != null) {
      empPapersDT = [];
      json['empPapersDT'].forEach((v) {
        empPapersDT?.add(EmpPapersDt.fromJson(v));
      });
    }
    if (json['empRenewalPapersDT'] != null) {
      empRenewalPapersDT = [];
      json['empRenewalPapersDT'].forEach((v) {
        empRenewalPapersDT?.add(EmpRenewalPapersDt.fromJson(v));
      });
    }
  }
  List<Profile>? profile;
  List<EmpPapersDt>? empPapersDT;
  List<EmpRenewalPapersDt>? empRenewalPapersDT;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (profile != null) {
      map['Profile'] = profile?.map((v) => v.toJson()).toList();
    }
    if (empPapersDT != null) {
      map['empPapersDT'] = empPapersDT?.map((v) => v.toJson()).toList();
    }
    if (empRenewalPapersDT != null) {
      map['empRenewalPapersDT'] = empRenewalPapersDT?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}