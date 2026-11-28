class FoodItem {
  final int? id;
  final String name;
  final double price;

  FoodItem({
    this.id,
    required this.name,
    required this.price,
  });

  // Convert a FoodItem object into a database record.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }

  // Convert a database record into a FoodItem object.
  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'],
      name: map['name'],
      price: (map['price'] as num).toDouble(),
    );
  }
}