import 'user_model.dart';
import 'car_model.dart';

class BookingModel {
  final String id;
  final UserModel? user;
  final CarModel? car;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String status;

  BookingModel({
    required this.id,
    this.user,
    this.car,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.status,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'],
      user: json['user'] != null && json['user'] is Map<String, dynamic> 
          ? UserModel.fromJson(json['user']) 
          : null,
      car: json['car'] != null && json['car'] is Map<String, dynamic>
          ? CarModel.fromJson(json['car'])
          : null,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: json['status'],
    );
  }
}
