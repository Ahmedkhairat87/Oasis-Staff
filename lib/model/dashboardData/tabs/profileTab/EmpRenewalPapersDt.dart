class EmpRenewalPapersDt {
  EmpRenewalPapersDt({
      this.licID, 
      this.paperDescAR, 
      this.licFrom, 
      this.licTo, 
      this.remarks,});

  EmpRenewalPapersDt.fromJson(dynamic json) {
    licID = json['licID'];
    paperDescAR = json['PaperDescAR'];
    licFrom = json['licFrom'];
    licTo = json['licTo'];
    remarks = json['remarks'];
  }
  num? licID;
  String? paperDescAR;
  String? licFrom;
  String? licTo;
  String? remarks;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['licID'] = licID;
    map['PaperDescAR'] = paperDescAR;
    map['licFrom'] = licFrom;
    map['licTo'] = licTo;
    map['remarks'] = remarks;
    return map;
  }

}