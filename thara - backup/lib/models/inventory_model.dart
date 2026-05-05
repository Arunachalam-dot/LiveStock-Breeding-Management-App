class InventoryItem {
  final int? id;
  final String productName;
  final String productType;
  final int quantity;
  final String? profileId;
  final String? createdAt;
  final String? updatedAt;

  InventoryItem({
    this.id,
    required this.productName,
    required this.productType,
    required this.quantity,
    this.profileId,
    this.createdAt,
    this.updatedAt,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      productName: json['product_name'],
      productType: json['product_type'],
      quantity: json['quantity'],
      profileId: json['profile_id']?.toString(),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'product_name': productName,
      'product_type': productType,
      'quantity': quantity,
    };
    if (profileId != null) {
      map['profile_id'] = profileId;
    }
    return map;
  }
}
