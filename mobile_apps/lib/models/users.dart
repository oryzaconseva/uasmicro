class User {
  final int id;
  final String name;
  final String nim;
  final String whatsapp;

  User({required this.id, required this.name, required this.nim, required this.whatsapp});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      nim: json['nim'],
      whatsapp: json['whatsapp'] ?? "-", 
    );
  }
}