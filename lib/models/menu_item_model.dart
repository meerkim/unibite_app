class MenuItem {
  final int id;
  final int vendorId;
  final String name;
  final String description;
  final double price;
  final String category;
  final String? image;
  final bool isAvailable;
  final int preparationTime;
  final Dietary dietary;
  final List<Customization>? customizations;

  MenuItem({
    required this.id,
    required this.vendorId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.image,
    required this.isAvailable,
    required this.preparationTime,
    required this.dietary,
    this.customizations,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      vendorId: json['vendor_id'],
      name: json['name'],
      description: json['description'],
      price: double.parse(json['price_raw'].toString()),
      category: json['category'],
      image: json['image'],
      isAvailable: json['is_available'],
      preparationTime: json['preparation_time'],
      dietary: Dietary.fromJson(json['dietary']),
      customizations: json['customizations'] != null
          ? (json['customizations'] as List)
              .map((c) => Customization.fromJson(c))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendor_id': vendorId,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'image': image,
      'is_available': isAvailable,
      'preparation_time': preparationTime,
      'dietary': dietary.toJson(),
      'customizations': customizations?.map((c) => c.toJson()).toList(),
    };
  }
}

class Dietary {
  final bool vegetarian;
  final bool vegan;
  final bool glutenFree;
  final bool spicy;

  Dietary({
    required this.vegetarian,
    required this.vegan,
    required this.glutenFree,
    required this.spicy,
  });

  factory Dietary.fromJson(Map<String, dynamic> json) {
    return Dietary(
      vegetarian: json['vegetarian'] ?? false,
      vegan: json['vegan'] ?? false,
      glutenFree: json['gluten_free'] ?? false,
      spicy: json['spicy'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vegetarian': vegetarian,
      'vegan': vegan,
      'gluten_free': glutenFree,
      'spicy': spicy,
    };
  }
}

class Customization {
  final String name;
  final List<String> options;
  final bool required;

  Customization({
    required this.name,
    required this.options,
    required this.required,
  });

  factory Customization.fromJson(Map<String, dynamic> json) {
    return Customization(
      name: json['name'],
      options: List<String>.from(json['options']),
      required: json['required'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'options': options,
      'required': required,
    };
  }
}
