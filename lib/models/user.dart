class User {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? photoUrl; // Добавьте это поле
  final DateTime createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.photoUrl, // Добавьте это поле
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      photoUrl: json['photoUrl'], // Добавьте это поле
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'photoUrl': photoUrl, // Добавьте это поле
      'createdAt': createdAt.toIso8601String(),
    };
  }
}