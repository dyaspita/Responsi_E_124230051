class Restaurant {
  final String id;
  final String name;
  final String description;
  final String pictureId;
  final String city;
  final String? address; 
  final double rating;
  final List<dynamic>? categories; 
  final Map<String, dynamic>? menus; 
  
  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.pictureId,
    required this.city,
    this.address,
    required this.rating,
    this.categories,
    this.menus,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      pictureId: json['pictureId'] as String,
      city: json['city'] as String,
      rating: (json['rating'] as num).toDouble(),
      
      address: json['address'] as String?,
      categories: json['categories'] as List<dynamic>?,
      menus: json['menus'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    String categoriesString = '';
    if (categories != null && categories!.isNotEmpty) {
      categoriesString = categories!
          .map((item) {
            return item is Map ? item['name'] : item; 
          })
          .join(', ');
    }

    return {
      'id': id,
      'name': name,
      'description': description,
      'pictureId': pictureId,
      'city': city,
      'address': address ?? '', 
      'rating': rating,
      'categories': categoriesString,
    };
  }

  factory Restaurant.fromMap(Map<String, dynamic> map) {
    List<String>? parsedCategories;
    if (map['categories'] != null && map['categories'].isNotEmpty) {
      parsedCategories = (map['categories'] as String)
          .split(', ')
          .where((s) => s.isNotEmpty)
          .toList();
    }
    
    return Restaurant(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      pictureId: map['pictureId'],
      city: map['city'],
      address: map['address'], 
      rating: map['rating'],
      categories: parsedCategories, 
      menus: null,
    );
  }
}