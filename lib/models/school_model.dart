class School {
  const School({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.board,
    required this.fees,
    required this.image,
    required this.description,
    required this.facilities,
    required this.contact,
  });

  final int id;
  final String name;
  final String location;
  final String address;
  final String board;
  final int fees;
  final String image;
  final String description;
  final List<String> facilities;
  final String contact;

  factory School.fromJson(Map<String, dynamic> json) {
    return School(
      id: json['id'] as int,
      name: json['name'] as String,
      location: json['location'] as String,
      address: json['address'] as String? ?? 'Address not available',
      board: json['board'] as String,
      fees: json['fees'] as int,
      image: json['image'] as String,
      description: json['description'] as String,
      facilities: List<String>.from(json['facilities'] as List<dynamic>),
      contact: json['contact'] as String,
    );
  }

  String get imagePath => 'assets/images/$image';

  String get formattedFees => 'Rs. ${fees.toString()} / year';
}
