class EmpPapersDt {
  EmpPapersDt({
      this.empDocumentID, 
      this.paperDescEN, 
      this.attachedfile, 
      this.papersidedescen, 
      this.docRemarks, 
      this.editdate, 
      this.empDocumentDate, 
      this.attachedfile2,});

  EmpPapersDt.fromJson(dynamic json) {
    empDocumentID = json['empDocumentID'];
    paperDescEN = json['PaperDescEN'];
    attachedfile = json['attachedfile'];
    papersidedescen = json['papersidedescen'];
    docRemarks = json['DocRemarks'];
    editdate = json['editdate'];
    empDocumentDate = json['EmpDocumentDate'];
    attachedfile2 = json['attachedfile2'];
  }
  num? empDocumentID;
  String? paperDescEN;
  String? attachedfile;
  String? papersidedescen;
  String? docRemarks;
  String? editdate;
  String? empDocumentDate;
  String? attachedfile2;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['empDocumentID'] = empDocumentID;
    map['PaperDescEN'] = paperDescEN;
    map['attachedfile'] = attachedfile;
    map['papersidedescen'] = papersidedescen;
    map['DocRemarks'] = docRemarks;
    map['editdate'] = editdate;
    map['EmpDocumentDate'] = empDocumentDate;
    map['attachedfile2'] = attachedfile2;
    return map;
  }

}