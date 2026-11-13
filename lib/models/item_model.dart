enum ItemStatus {
  lost,
  found,
}

class ItemModel {
  final String id;
  final String name;
  final String category;
  final String location;
  final String date;
  final String description;
  final ItemStatus status;
  final String reporter;
  final String imageUrl;

  const ItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.status,
    required this.reporter,
    required this.imageUrl,
  });
}
