class CategoryItem {
  final String id;
  final String name;
  final String description;
  final String? badge;
  final String iconKey;
  final String? imageUrl;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.description,
    this.badge,
    required this.iconKey,
    this.imageUrl,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      badge: json['badge']?.toString(),
      iconKey: json['iconKey']?.toString() ?? 'sparkles',
      imageUrl: json['imageUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'badge': badge,
        'iconKey': iconKey,
        'imageUrl': imageUrl,
      };
}

