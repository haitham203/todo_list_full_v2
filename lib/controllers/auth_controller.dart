import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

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
        
        // Save user data (without tokens)
        Map<String, dynamic> userDataToSave = {
          'id': data['id'],
          'username': data['username'],
          'email': data['email'],
          'firstName': data['firstName'] ?? '',
          'lastName': data['lastName'] ?? '',
          'image': data['image'] ?? '',
        };
        _box.write(_userKey, userDataToSave);
        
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
}