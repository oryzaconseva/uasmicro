class Item {
  final int id;
  final String title;
  final String description;
  final String type; 
  final String date;
  final String location; 
  final String status;   
  final String? imageUrl; 

  Item({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.date,
    required this.location,
    required this.status,
    this.imageUrl,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: json['type'],
      date: json['date'].toString().split('T')[0], 
      location: json['location_id'].toString(), 
      status: json['status'],
      imageUrl: json['image_url'],
    );
  }
}