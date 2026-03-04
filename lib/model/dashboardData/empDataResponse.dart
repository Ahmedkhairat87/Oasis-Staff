class EmpData {
  EmpData({this.empNo, this.activeFlag, this.mangFlag});

  EmpData.fromJson(dynamic json) {
    empNo = json['emp_no'];
    activeFlag = json['active_Flag'];
    mangFlag = json['MangFlag'];
  }

  num? empNo;
  num? activeFlag;
  num? mangFlag;

  Map<String, dynamic> toJson() {
    return {
      'emp_no': empNo,
      'active_Flag': activeFlag,
      'MangFlag': mangFlag,
    };
  }
}