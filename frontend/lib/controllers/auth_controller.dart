import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  final ApiService _apiService = ApiService();
  final _storage = const FlutterSecureStorage();

  var user = Rxn<UserModel>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    String? userData = await _storage.read(key: 'user');
    if (userData != null) {
      user.value = UserModel.fromJson(jsonDecode(userData));
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post('/users/login', {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Login Success Data: $data'); // Debug log
        user.value = UserModel.fromJson(data);
        await _storage.write(key: 'token', value: user.value!.token);
        await _storage.write(key: 'user', value: jsonEncode(user.value!.toJson()));
        isLoading.value = false;
        return true;
      } else {
        Get.snackbar('Error', 'Invalid email or password');
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
      isLoading.value = false;
      return false;
    }
  }

  Future<bool> updateProfile({required String name, required String email, String? password}) async {
    try {
      isLoading.value = true;
      final Map<String, dynamic> data = {
        'name': name,
        'email': email,
      };
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
      }

      final response = await _apiService.put('/users/profile', data);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        user.value = UserModel.fromJson(responseData);
        await _storage.write(key: 'user', value: jsonEncode(user.value!.toJson()));
        if (responseData['token'] != null) {
          await _storage.write(key: 'token', value: responseData['token']);
        }
        Get.snackbar('Success', 'Profile updated successfully');
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        Get.snackbar('Error', errorData['message'] ?? 'Failed to update profile');
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register(String name, String email, String password) async {

    try {
      isLoading.value = true;
      final response = await _apiService.post('/users/register', {
        'name': name,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        user.value = UserModel.fromJson(data);
        await _storage.write(key: 'token', value: user.value!.token);
        await _storage.write(key: 'user', value: jsonEncode(user.value!.toJson()));
        isLoading.value = false;
        return true;
      } else {
        Get.snackbar('Error', 'Registration failed');
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
      isLoading.value = false;
      return false;
    }
  }

  void logout() async {
    await _storage.deleteAll();
    user.value = null;
    Get.offAllNamed('/login');
  }

  bool get isAdmin => user.value?.role == 'admin';
  bool get isLoggedIn => user.value != null;
}
