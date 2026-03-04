class EmpAtt {
  EmpAtt({
      this.tASerNo, 
      this.empNo, 
      this.attendanceDate, 
      this.empName, 
      this.schoolEmail, 
      this.groupName, 
      this.departmentID, 
      this.depthID, 
      this.empCateg, 
      this.branchID, 
      this.dayStatus, 
      this.inOutTime, 
      this.warningCount, 
      this.attendanceTime, 
      this.iNOUTStatus, 
      this.academicYearID, 
      this.dayNo, 
      this.dayRecordsCount, 
      this.minuteDifference, 
      this.overShortageTimeDuration, 
      this.timeType, 
      this.overShortageTimeStatus, 
      this.durationInTimeSpan, 
      this.durationInMinutes, 
      this.permissionDelayType, 
      this.permissionDelaySer, 
      this.monthSer, 
      this.monthNo, 
      this.profileID, 
      this.createdBy, 
      this.payRollConfirm, 
      this.checkInOutStatus, 
      this.editedDate, 
      this.hasTransaction, 
      this.attendanceStatus, 
      this.checkInOut, 
      this.reason, 
      this.statusDesc, 
      this.perBtnStatus, 
      this.aBSBtnStatus,});

  EmpAtt.fromJson(dynamic json) {
    tASerNo = json['TASerNo'];
    empNo = json['EmpNo'];
    attendanceDate = json['AttendanceDate'];
    empName = json['EmpName'];
    schoolEmail = json['SchoolEmail'];
    groupName = json['GroupName'];
    departmentID = json['DepartmentID'];
    depthID = json['DepthID'];
    empCateg = json['EmpCateg'];
    branchID = json['BranchID'];
    dayStatus = json['DayStatus'];
    inOutTime = json['inOutTime'];
    warningCount = json['WarningCount'];
    attendanceTime = json['AttendanceTime'];
    iNOUTStatus = json['IN_OUT_Status'];
    academicYearID = json['AcademicYearID'];
    dayNo = json['DayNo'];
    dayRecordsCount = json['DayRecordsCount'];
    minuteDifference = json['MinuteDifference'];
    overShortageTimeDuration = json['OverShortageTimeDuration'];
    timeType = json['TimeType'];
    overShortageTimeStatus = json['OverShortageTimeStatus'];
    durationInTimeSpan = json['DurationInTimeSpan'];
    durationInMinutes = json['DurationInMinutes'];
    permissionDelayType = json['PermissionDelayType'];
    permissionDelaySer = json['PermissionDelaySer'];
    monthSer = json['MonthSer'];
    monthNo = json['MonthNo'];
    profileID = json['ProfileID'];
    createdBy = json['CreatedBy'];
    payRollConfirm = json['PayRollConfirm'];
    checkInOutStatus = json['CheckInOutStatus'];
    editedDate = json['editedDate'];
    hasTransaction = json['HasTransaction'];
    attendanceStatus = json['AttendanceStatus'];
    checkInOut = json['CheckInOut'];
    reason = json['Reason'];
    statusDesc = json['statusDesc'];
    perBtnStatus = json['perBtnStatus'];
    aBSBtnStatus = json['ABSBtnStatus'];
  }
  dynamic tASerNo;
  dynamic empNo;
  String? attendanceDate;
  dynamic empName;
  dynamic schoolEmail;
  dynamic groupName;
  dynamic departmentID;
  dynamic depthID;
  dynamic empCateg;
  dynamic branchID;
  dynamic dayStatus;
  dynamic inOutTime;
  dynamic warningCount;
  String? attendanceTime;
  dynamic iNOUTStatus;
  dynamic academicYearID;
  dynamic dayNo;
  dynamic dayRecordsCount;
  dynamic minuteDifference;
  String? overShortageTimeDuration;
  dynamic timeType;
  dynamic overShortageTimeStatus;
  dynamic durationInTimeSpan;
  dynamic durationInMinutes;
  dynamic permissionDelayType;
  dynamic permissionDelaySer;
  dynamic monthSer;
  dynamic monthNo;
  dynamic profileID;
  dynamic createdBy;
  dynamic payRollConfirm;
  dynamic checkInOutStatus;
  dynamic editedDate;
  dynamic hasTransaction;
  dynamic attendanceStatus;
  String? checkInOut;
  String? reason;
  String? statusDesc;
  String? perBtnStatus;
  String? aBSBtnStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['TASerNo'] = tASerNo;
    map['EmpNo'] = empNo;
    map['AttendanceDate'] = attendanceDate;
    map['EmpName'] = empName;
    map['SchoolEmail'] = schoolEmail;
    map['GroupName'] = groupName;
    map['DepartmentID'] = departmentID;
    map['DepthID'] = depthID;
    map['EmpCateg'] = empCateg;
    map['BranchID'] = branchID;
    map['DayStatus'] = dayStatus;
    map['inOutTime'] = inOutTime;
    map['WarningCount'] = warningCount;
    map['AttendanceTime'] = attendanceTime;
    map['IN_OUT_Status'] = iNOUTStatus;
    map['AcademicYearID'] = academicYearID;
    map['DayNo'] = dayNo;
    map['DayRecordsCount'] = dayRecordsCount;
    map['MinuteDifference'] = minuteDifference;
    map['OverShortageTimeDuration'] = overShortageTimeDuration;
    map['TimeType'] = timeType;
    map['OverShortageTimeStatus'] = overShortageTimeStatus;
    map['DurationInTimeSpan'] = durationInTimeSpan;
    map['DurationInMinutes'] = durationInMinutes;
    map['PermissionDelayType'] = permissionDelayType;
    map['PermissionDelaySer'] = permissionDelaySer;
    map['MonthSer'] = monthSer;
    map['MonthNo'] = monthNo;
    map['ProfileID'] = profileID;
    map['CreatedBy'] = createdBy;
    map['PayRollConfirm'] = payRollConfirm;
    map['CheckInOutStatus'] = checkInOutStatus;
    map['editedDate'] = editedDate;
    map['HasTransaction'] = hasTransaction;
    map['AttendanceStatus'] = attendanceStatus;
    map['CheckInOut'] = checkInOut;
    map['Reason'] = reason;
    map['statusDesc'] = statusDesc;
    map['perBtnStatus'] = perBtnStatus;
    map['ABSBtnStatus'] = aBSBtnStatus;
    return map;
  }

}