import 'dart:convert';
import 'package:get/get.dart';
import '../../models/car_model.dart';
import '../../services/api_service.dart';

class CarController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var cars = <CarModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCars();
  }

  Future<void> fetchCars() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await _apiService.get('/cars');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        cars.value = data.map((json) => CarModel.fromJson(json)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load cars');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addCar(Map<String, dynamic> carData) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post('/cars', carData);
      if (response.statusCode == 201) {
        fetchCars();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add car');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateCar(String id, Map<String, dynamic> carData) async {
    try {
      isLoading.value = true;
      final response = await _apiService.put('/cars/$id', carData);
      if (response.statusCode == 200) {
        fetchCars();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update car');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deleteCar(String id) async {
    try {
      final response = await _apiService.delete('/cars/$id');
      if (response.statusCode == 200) {
        fetchCars();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete car');
      return false;
    }
  }
}
