class Property {
  final String? id;
  final String title;
  final String description;
  final String location;
  final String propertyType; // Rent, PG, Flat, House, Apartment, Room
  final double rent;
  final double areaSqFt;
  final int bedrooms;
  final String furnishing; // Furnished, Semi-Furnished, Unfurnished
  final String ownerName;
  final String ownerPhone;
  final String imageUrl;
  final String status; // 'pending', 'approved', 'rejected'
  final String createdBy;

  Property({
    this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.propertyType,
    required this.rent,
    required this.areaSqFt,
    required this.bedrooms,
    required this.furnishing,
    required this.ownerName,
    required this.ownerPhone,
    required this.imageUrl,
    this.status = 'approved',
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'propertyType': propertyType,
      'rent': rent,
      'areaSqFt': areaSqFt,
      'bedrooms': bedrooms,
      'furnishing': furnishing,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'imageUrl': imageUrl,
      'status': status,
      'createdBy': createdBy,
      'createdAt': DateTime.now(),
    };
  }

  factory Property.fromMap(Map<String, dynamic> map, String docId) {
    return Property(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      propertyType: map['propertyType'] ?? 'Flat',
      rent: (map['rent'] as num?)?.toDouble() ?? 0.0,
      areaSqFt: (map['areaSqFt'] as num?)?.toDouble() ?? 0.0,
      bedrooms: (map['bedrooms'] as num?)?.toInt() ?? 1,
      furnishing: map['furnishing'] ?? 'Unfurnished',
      ownerName: map['ownerName'] ?? '',
      ownerPhone: map['ownerPhone'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      status: map['status'] ?? 'approved',
      createdBy: map['createdBy'] ?? '',
    );
  }
}