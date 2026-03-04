class Profile {
  Profile({
      this.empTitle, 
      this.empNo, 
      this.firstName, 
      this.middlename, 
      this.lastname, 
      this.empNameAR, 
      this.empName, 
      this.joinedSchoolyear, 
      this.empBarcode, 
      this.empPic, 
      this.empNameID, 
      this.addresse1, 
      this.addresse2, 
      this.hireDate, 
      this.birthDate, 
      this.activeFlag, 
      this.empTitle1, 
      this.actualEditdate, 
      this.genderDescAR, 
      this.genderDescEN, 
      this.genderDescFR, 
      this.empReligion, 
      this.empemailPersonel, 
      this.schoolemail, 
      this.nationalityDescriptionAR, 
      this.nationalityDescriptionEN, 
      this.nationalityDescriptionFR, 
      this.appliedrules, 
      this.idno, 
      this.iddate, 
      this.idlocation, 
      this.mobileTel1, 
      this.mobileTel2, 
      this.homeTel, 
      this.maincategoryDescEN, 
      this.passportNo, 
      this.passportDate, 
      this.passportLocation, 
      this.contracttype, 
      this.empDeviceNo, 
      this.empName1, 
      this.branchID, 
      this.iDExpDate, 
      this.addresse11, 
      this.addresse21, 
      this.masterQualAr, 
      this.masterQualEn, 
      this.masterQualFr, 
      this.masterQualAr1, 
      this.masterQualEn1, 
      this.masterQualFr1, 
      this.insuranceDate, 
      this.jobAr, 
      this.jobFr, 
      this.labOfficeNo, 
      this.govMidIdNo, 
      this.fstWorkLicDate, 
      this.howMRenewWorkLic, 
      this.sourcQual, 
      this.yearQual, 
      this.empInsurNo, 
      this.empReligion1, 
      this.maritalStatusAr, 
      this.maritalStatusEn, 
      this.maritalStatusfr, 
      this.terminationDate, 
      this.terminationReason, 
      this.fstWorkLicNo, 
      this.fstWorkLicNo2, 
      this.expYears, 
      this.expComment,});

  Profile.fromJson(dynamic json) {
    empTitle = json['emp_title'];
    empNo = json['emp_no'];
    firstName = json['firstName'];
    middlename = json['middlename'];
    lastname = json['lastname'];
    empNameAR = json['emp_name_AR'];
    empName = json['emp_name'];
    joinedSchoolyear = json['joined_schoolyear'];
    empBarcode = json['emp_barcode'];
    empPic = json['emp_pic'];
    empNameID = json['emp_name_ID'];
    addresse1 = json['addresse1'];
    addresse2 = json['addresse2'];
    hireDate = json['hire_date'];
    birthDate = json['birth_date'];
    activeFlag = json['active_flag'];
    empTitle1 = json['emp_title1'];
    actualEditdate = json['actual_editdate'];
    genderDescAR = json['GenderDescAR'];
    genderDescEN = json['GenderDescEN'];
    genderDescFR = json['GenderDescFR'];
    empReligion = json['emp_religion'];
    empemailPersonel = json['empemail_personel'];
    schoolemail = json['schoolemail'];
    nationalityDescriptionAR = json['NationalityDescriptionAR'];
    nationalityDescriptionEN = json['NationalityDescriptionEN'];
    nationalityDescriptionFR = json['NationalityDescriptionFR'];
    appliedrules = json['appliedrules'];
    idno = json['idno'];
    iddate = json['iddate'];
    idlocation = json['idlocation'];
    mobileTel1 = json['mobileTel1'];
    mobileTel2 = json['mobileTel2'];
    homeTel = json['home_tel'];
    maincategoryDescEN = json['MaincategoryDescEN'];
    passportNo = json['PassportNo'];
    passportDate = json['PassportDate'];
    passportLocation = json['PassportLocation'];
    contracttype = json['contracttype'];
    empDeviceNo = json['emp_device_no'];
    empName1 = json['emp_name1'];
    branchID = json['branchID'];
    iDExpDate = json['IDExpDate'];
    addresse11 = json['addresse11'];
    addresse21 = json['addresse21'];
    masterQualAr = json['masterQualAr'];
    masterQualEn = json['masterQualEn'];
    masterQualFr = json['masterQualFr'];
    masterQualAr1 = json['masterQualAr1'];
    masterQualEn1 = json['masterQualEn1'];
    masterQualFr1 = json['masterQualFr1'];
    insuranceDate = json['insuranceDate'];
    jobAr = json['jobAr'];
    jobFr = json['jobFr'];
    labOfficeNo = json['labOfficeNo'];
    govMidIdNo = json['GovMidIdNo'];
    fstWorkLicDate = json['FstWorkLicDate'];
    howMRenewWorkLic = json['howMRenewWorkLic'];
    sourcQual = json['sourcQual'];
    yearQual = json['yearQual'];
    empInsurNo = json['empInsurNo'];
    empReligion1 = json['emp_religion1'];
    maritalStatusAr = json['MaritalStatusAr'];
    maritalStatusEn = json['MaritalStatusEn'];
    maritalStatusfr = json['MaritalStatusfr'];
    terminationDate = json['termination_date'];
    terminationReason = json['termination_reason'];
    fstWorkLicNo = json['FstWorkLicNo'];
    fstWorkLicNo2 = json['FstWorkLicNo2'];
    expYears = json['expYears'];
    expComment = json['expComment'];
  }
  String? empTitle;
  num? empNo;
  String? firstName;
  String? middlename;
  String? lastname;
  String? empNameAR;
  String? empName;
  String? joinedSchoolyear;
  String? empBarcode;
  String? empPic;
  dynamic empNameID;
  String? addresse1;
  String? addresse2;
  String? hireDate;
  String? birthDate;
  num? activeFlag;
  String? empTitle1;
  String? actualEditdate;
  String? genderDescAR;
  String? genderDescEN;
  dynamic genderDescFR;
  num? empReligion;
  String? empemailPersonel;
  String? schoolemail;
  dynamic nationalityDescriptionAR;
  dynamic nationalityDescriptionEN;
  String? nationalityDescriptionFR;
  dynamic appliedrules;
  String? idno;
  String? iddate;
  String? idlocation;
  String? mobileTel1;
  String? mobileTel2;
  String? homeTel;
  String? maincategoryDescEN;
  String? passportNo;
  String? passportDate;
  String? passportLocation;
  num? contracttype;
  String? empDeviceNo;
  String? empName1;
  num? branchID;
  String? iDExpDate;
  String? addresse11;
  String? addresse21;
  String? masterQualAr;
  dynamic masterQualEn;
  dynamic masterQualFr;
  String? masterQualAr1;
  dynamic masterQualEn1;
  dynamic masterQualFr1;
  String? insuranceDate;
  String? jobAr;
  String? jobFr;
  num? labOfficeNo;
  String? govMidIdNo;
  String? fstWorkLicDate;
  String? howMRenewWorkLic;
  num? sourcQual;
  String? yearQual;
  String? empInsurNo;
  num? empReligion1;
  String? maritalStatusAr;
  String? maritalStatusEn;
  String? maritalStatusfr;
  dynamic terminationDate;
  num? terminationReason;
  String? fstWorkLicNo;
  String? fstWorkLicNo2;
  String? expYears;
  String? expComment;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['emp_title'] = empTitle;
    map['emp_no'] = empNo;
    map['firstName'] = firstName;
    map['middlename'] = middlename;
    map['lastname'] = lastname;
    map['emp_name_AR'] = empNameAR;
    map['emp_name'] = empName;
    map['joined_schoolyear'] = joinedSchoolyear;
    map['emp_barcode'] = empBarcode;
    map['emp_pic'] = empPic;
    map['emp_name_ID'] = empNameID;
    map['addresse1'] = addresse1;
    map['addresse2'] = addresse2;
    map['hire_date'] = hireDate;
    map['birth_date'] = birthDate;
    map['active_flag'] = activeFlag;
    map['emp_title1'] = empTitle1;
    map['actual_editdate'] = actualEditdate;
    map['GenderDescAR'] = genderDescAR;
    map['GenderDescEN'] = genderDescEN;
    map['GenderDescFR'] = genderDescFR;
    map['emp_religion'] = empReligion;
    map['empemail_personel'] = empemailPersonel;
    map['schoolemail'] = schoolemail;
    map['NationalityDescriptionAR'] = nationalityDescriptionAR;
    map['NationalityDescriptionEN'] = nationalityDescriptionEN;
    map['NationalityDescriptionFR'] = nationalityDescriptionFR;
    map['appliedrules'] = appliedrules;
    map['idno'] = idno;
    map['iddate'] = iddate;
    map['idlocation'] = idlocation;
    map['mobileTel1'] = mobileTel1;
    map['mobileTel2'] = mobileTel2;
    map['home_tel'] = homeTel;
    map['MaincategoryDescEN'] = maincategoryDescEN;
    map['PassportNo'] = passportNo;
    map['PassportDate'] = passportDate;
    map['PassportLocation'] = passportLocation;
    map['contracttype'] = contracttype;
    map['emp_device_no'] = empDeviceNo;
    map['emp_name1'] = empName1;
    map['branchID'] = branchID;
    map['IDExpDate'] = iDExpDate;
    map['addresse11'] = addresse11;
    map['addresse21'] = addresse21;
    map['masterQualAr'] = masterQualAr;
    map['masterQualEn'] = masterQualEn;
    map['masterQualFr'] = masterQualFr;
    map['masterQualAr1'] = masterQualAr1;
    map['masterQualEn1'] = masterQualEn1;
    map['masterQualFr1'] = masterQualFr1;
    map['insuranceDate'] = insuranceDate;
    map['jobAr'] = jobAr;
    map['jobFr'] = jobFr;
    map['labOfficeNo'] = labOfficeNo;
    map['GovMidIdNo'] = govMidIdNo;
    map['FstWorkLicDate'] = fstWorkLicDate;
    map['howMRenewWorkLic'] = howMRenewWorkLic;
    map['sourcQual'] = sourcQual;
    map['yearQual'] = yearQual;
    map['empInsurNo'] = empInsurNo;
    map['emp_religion1'] = empReligion1;
    map['MaritalStatusAr'] = maritalStatusAr;
    map['MaritalStatusEn'] = maritalStatusEn;
    map['MaritalStatusfr'] = maritalStatusfr;
    map['termination_date'] = terminationDate;
    map['termination_reason'] = terminationReason;
    map['FstWorkLicNo'] = fstWorkLicNo;
    map['FstWorkLicNo2'] = fstWorkLicNo2;
    map['expYears'] = expYears;
    map['expComment'] = expComment;
    return map;
  }

}