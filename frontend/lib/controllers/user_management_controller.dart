import 'dart:convert';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserManagementController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var users = <UserModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllUsers();
  }

  Future<void> fetchAllUsers() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await _apiService.get('/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        users.value = data.map((json) => UserModel.fromJson(json)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load users');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserRole(String id, String role) async {
    try {
      final response = await _apiService.put('/users/$id/role', {'role': role});
      if (response.statusCode == 200) {
        fetchAllUsers();
        Get.snackbar('Success', 'Role updated to $role');
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar('Error', data['message'] ?? 'Failed to update role');
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      final response = await _apiService.delete('/users/$id');
      if (response.statusCode == 200) {
        fetchAllUsers();
        Get.snackbar('Success', 'User deleted');
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar('Error', data['message'] ?? 'Failed to delete user');
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
    }
  }
}
