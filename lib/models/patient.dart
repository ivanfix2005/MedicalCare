class Patient {
  final String id;
  final String fullName;
  final int age;
  final String gender;
  final List<String> diagnoses;
  final String address;
  final double? latitude;
  final double? longitude;
  final String mobilityLevel;
  final String? specialRequirements;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.diagnoses,
    required this.address,
    this.latitude,
    this.longitude,
    required this.mobilityLevel,
    this.specialRequirements,
    required this.createdAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      fullName: json['fullName'],
      age: json['age'],
      gender: json['gender'],
      diagnoses: List<String>.from(json['diagnoses']),
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      mobilityLevel: json['mobilityLevel'],
      specialRequirements: json['specialRequirements'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'diagnoses': diagnoses,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'mobilityLevel': mobilityLevel,
      'specialRequirements': specialRequirements,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}