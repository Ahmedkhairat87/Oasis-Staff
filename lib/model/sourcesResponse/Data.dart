class Data {
  Data({
      this.empNo, 
      this.empName, 
      this.empCateg, 
      this.passFlag, 
      this.schoolemail,
      this.emp_pic,
      this.jobFr,
      this.jobEn,
      this.jobAr,
      this.mangFlag,});

  Data.fromJson(dynamic json) {
    empNo = json['emp_no'];
    empName = json['emp_name'];
    empCateg = json['emp_categ'];
    passFlag = json['passFlag'];
    schoolemail = json['schoolemail'];
    emp_pic = json['emp_pic'];
    jobFr = json['jobFr'];
    jobEn = json['jobEn'];
    jobAr = json['jobAr'];
    mangFlag = json['MangFlag'];
  }
  num? empNo;
  String? empName;
  num? empCateg;
  num? passFlag;
  String? schoolemail;
  String? emp_pic ;
  String? jobFr ;
  String? jobEn ;
  String? jobAr ;
  String? mangFlag;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['emp_no'] = empNo;
    map['emp_name'] = empName;
    map['emp_categ'] = empCateg;
    map['passFlag'] = passFlag;
    map['schoolemail'] = schoolemail;
    map['emp_pic'] = emp_pic ;
    map['jobFr'] = jobFr ;
    map['jobEn'] = jobEn ;
    map['jobAr'] = jobAr ;
    map['MangFlag'] = mangFlag;
    return map;
  }

}