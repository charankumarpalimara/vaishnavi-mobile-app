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
}

