class APIManager {
  static const fixedURL = "https://api1.oasisdemaadi.com/api/AdminTeacher/";

  static String loginAPI = "${fixedURL}Login";
  static String accountStatus = "${fixedURL}checkStatus";

  //SideMenu
  static String changeSubMenu = "${fixedURL}ChangeMenu";

  //Profile
  static String getProfileData = "${fixedURL}empProfile";

  //HR Section
  static String getCurrentMonthAttend = "${fixedURL}HRATT";
  static String getAllMonthsAttend = "${fixedURL}HRATTMonths";


  // ✅ TODO: replace "GoogleLogin" with the real endpoint name you have on backend
  static String googleLoginAPI = "${fixedURL}GoogleLogin";
}