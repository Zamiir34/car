import 'dart:convert';
import 'package:get/get.dart';
import '../models/report_model.dart';
import '../services/api_service.dart';

class ReportController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var summary = Rxn<ReportSummary>();
  var isLoading = false.obs;

  Future<void> fetchSummaryReport() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get('/reports/summary');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          summary.value = ReportSummary.fromJson(data['data']);
        }
      } else {
        Get.snackbar('Error', 'Failed to fetch report summary');
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong while fetching reports');
    } finally {
      isLoading.value = false;
    }
  }
}
