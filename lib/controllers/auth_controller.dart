import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../db/db_helper.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  final _box = GetStorage();
  final String _tokenKey = 'accessToken';
  final String _refreshTokenKey = 'refreshToken';
  final String _userKey = 'userData';

  var isLoggedIn = false.obs;
  var isLoading = false.obs;
  var userData = {}.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    String? token = _box.read(_tokenKey);
    if (token != null && token.isNotEmpty) {
      isLoggedIn.value = true;
      var savedUser = _box.read(_userKey);
      if (savedUser != null) {
        userData.value = savedUser;
      }
    } else {
      isLoggedIn.value = false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      isLoading.value = true;
      
      final response = await http.post(
        Uri.parse('https://dummyjson.com/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'expiresInMins': 30,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        
        // Save tokens
        _box.write(_tokenKey, data['accessToken']);
        _box.write(_refreshTokenKey, data['refreshToken']);
        
        // Save basic user data to GetStorage for quick access
        Map<String, dynamic> userDataToSave = {
          'id': data['id'],
          'username': data['username'],
          'email': data['email'],
          'firstName': data['firstName'] ?? '',
          'lastName': data['lastName'] ?? '',
          'image': data['image'] ?? '',
        };
        _box.write(_userKey, userDataToSave);
        
        // Fetch full user data from API and save to local database
        await _fetchAndSaveUserData(data['id'], data['accessToken'], userDataToSave);
        
        userData.value = userDataToSave;
        isLoggedIn.value = true;
        isLoading.value = false;
        
        // Navigate to home - we'll handle this in login screen
        return true;
      } else {
        isLoading.value = false;
        var errorData = jsonDecode(response.body);
        Get.snackbar(
          'خطأ في تسجيل الدخول',
          errorData['message'] ?? 'اسم المستخدم أو كلمة المرور غير صحيحة',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء الاتصال. يرجى المحاولة مرة أخرى',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return false;
    }
  }

  void logout() {
    _box.remove(_tokenKey);
    _box.remove(_refreshTokenKey);
    _box.remove(_userKey);
    isLoggedIn.value = false;
    userData.value = {};
    // Navigate will be handled by the calling screen
  }

  String? getAccessToken() {
    return _box.read(_tokenKey);
  }

  bool getIsLoggedIn() {
    return _box.read(_tokenKey) != null;
  }

  // Fetch full user data from API and save to local database
  Future<void> _fetchAndSaveUserData(int userId, String token, Map<String, dynamic> basicUserData) async {
    try {
      // Fetch user data from API
      final response = await http.get(
        Uri.parse('https://dummyjson.com/users/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        var userDataFromApi = jsonDecode(response.body);
        
        // Create User model from API response
        User user = User.fromJson(userDataFromApi);
        
        // Save to local database
        await DBHelper.instance.insertUser(user);
        
        print('تم حفظ بيانات المستخدم في قاعدة البيانات المحلية');
      } else {
        print('فشل جلب بيانات المستخدم من API: ${response.statusCode}');
        // If API call fails, save basic data from login response
        User user = User(
          id: basicUserData['id'],
          username: basicUserData['username'],
          email: basicUserData['email'],
          firstName: basicUserData['firstName'],
          lastName: basicUserData['lastName'],
          image: basicUserData['image'],
        );
        await DBHelper.instance.insertUser(user);
        print('تم حفظ البيانات الأساسية للمستخدم في قاعدة البيانات المحلية');
      }
    } catch (e) {
      print('خطأ في جلب بيانات المستخدم: $e');
      // If API call fails, save basic data from login response
      try {
        User user = User(
          id: basicUserData['id'],
          username: basicUserData['username'],
          email: basicUserData['email'],
          firstName: basicUserData['firstName'],
          lastName: basicUserData['lastName'],
          image: basicUserData['image'],
        );
        await DBHelper.instance.insertUser(user);
        print('تم حفظ البيانات الأساسية للمستخدم في قاعدة البيانات المحلية');
      } catch (dbError) {
        print('خطأ في حفظ بيانات المستخدم في قاعدة البيانات: $dbError');
      }
    }
  }

  // Get user data from local database
  Future<User?> getUserFromDatabase() async {
    try {
      int? userId = userData['id'];
      if (userId != null) {
        return await DBHelper.instance.getUserById(userId);
      }
      return await DBHelper.instance.getCurrentUser();
    } catch (e) {
      print('خطأ في جلب بيانات المستخدم من قاعدة البيانات: $e');
      return null;
    }
  }
}