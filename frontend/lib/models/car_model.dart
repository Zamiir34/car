class CarModel {
  final String id;
  final String name;
  final String brand;
  final String model;
  final double pricePerDay;
  final String availabilityStatus;
  final String imageUrl;

  CarModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    required this.pricePerDay,
    required this.availabilityStatus,
    required this.imageUrl,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['_id'],
      name: json['name'],
      brand: json['brand'],
      model: json['model'],
      pricePerDay: (json['pricePerDay'] as num).toDouble(),
      availabilityStatus: json['availabilityStatus'],
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'brand': brand,
      'model': model,
      'pricePerDay': pricePerDay,
      'availabilityStatus': availabilityStatus,
      'imageUrl': imageUrl,
    };
  }
}
