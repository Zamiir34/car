import 'dart:convert';
import 'package:get/get.dart';
import '../../models/booking_model.dart';
import '../../services/api_service.dart';

class BookingController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var myBookings = <BookingModel>[].obs;
  var allBookings = <BookingModel>[].obs;
  var isLoading = false.obs;

  Future<void> fetchMyBookings() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await _apiService.get('/bookings/mybookings');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        myBookings.value = data.map((json) => BookingModel.fromJson(json)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load bookings');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAllBookings() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await _apiService.get('/bookings');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        allBookings.value = data.map((json) => BookingModel.fromJson(json)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load all bookings');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createBooking(String carId, DateTime start, DateTime end, double total) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post('/bookings', {
        'carId': carId,
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
        'totalPrice': total,
      });

      if (response.statusCode == 201) {
        Get.snackbar('Success', 'Booking confirmed!');
        return true;
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar('Error', data['message'] ?? 'Booking failed');
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateBookingStatus(String id, String status) async {
    try {
      final response = await _apiService.put('/bookings/$id/status', {'status': status});
      if (response.statusCode == 200) {
        fetchAllBookings();
        Get.snackbar('Success', 'Status updated');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update status');
    }
  }
}
