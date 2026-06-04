// import 'package:shared_preferences/shared_preferences.dart';
//
// class SharedpreferenceHelper {
//   static String userIdKey = "USERKEY";
//   static String userNameKey = "USERNAMEKEY";
//   static String userEmailKey = "USEREMAILKEY";
//   static String userImageKey = "USERIMAGEKEY";
// }
//
// Future<bool> saveUserId(String getUserId) async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   return prefs.setString(userIdKey, getUserId);
// }
//
// Future<bool> saveUserName(String getUserName) async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   return prefs.setString(userNameKey, getUserName);
// }
//
// Future<bool> saveUserEmail(String getUserEmail) async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   return prefs.setString(userEmailKey, getUserEmail);
// }
//
// Future<bool> saveUserImage(String getUserImage) async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   return prefs.setString(userImageKey, getUserImage);
// }
import 'package:shared_preferences/shared_preferences.dart';

class SharedpreferenceHelper {
  static String userIdKey = "USERKEY";
  static String userNameKey = "USERNAMEKEY";
  static String userEmailKey = "USEREMAILKEY";
  static String userImageKey = "USERIMAGEKEY";

  // SAVE METHODS
  Future<bool> saveUserId(String getUserId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(SharedpreferenceHelper.userIdKey, getUserId);
  }

  Future<bool> saveUserName(String getUserName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(SharedpreferenceHelper.userNameKey, getUserName);
  }

  Future<bool> saveUserEmail(String getUserEmail) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(SharedpreferenceHelper.userEmailKey, getUserEmail);
  }

  Future<bool> saveUserImage(String getUserImage) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(SharedpreferenceHelper.userImageKey, getUserImage);
  }

  // GET METHODS (optional)
  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(SharedpreferenceHelper.userIdKey);
  }

  Future<String?> getUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(SharedpreferenceHelper.userNameKey);
  }

  Future<String?> getUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(SharedpreferenceHelper.userEmailKey);
  }

  Future<String?> getUserImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(SharedpreferenceHelper.userImageKey);
  }
}

