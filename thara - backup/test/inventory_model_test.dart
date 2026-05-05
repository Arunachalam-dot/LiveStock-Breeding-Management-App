import 'package:flutter_test/flutter_test.dart';
import 'package:thara/models/inventory_model.dart';
import 'dart:convert';

void main() {
  group('InventoryItem', () {
    test('fromJson creates a valid InventoryItem', () {
      final jsonString = '''
        {
            "id": 1,
            "product_name": "Straw",
            "product_type": "Straw",
            "quantity": 150,
            "created_at": "2025-12-08T12:16:45.000Z",
            "updated_at": "2025-12-08T12:16:45.000Z"
        }
      ''';
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      final item = InventoryItem.fromJson(jsonMap);

      expect(item.id, 1);
      expect(item.productName, "Straw");
      expect(item.productType, "Straw");
      expect(item.quantity, 150);
      expect(item.createdAt, "2025-12-08T12:16:45.000Z");
      expect(item.updatedAt, "2025-12-08T12:16:45.000Z");
    });

    test('toJson creates a valid map', () {
      final item = InventoryItem(
        productName: "Straw",
        productType: "Straw",
        quantity: 150,
      );

      final jsonMap = item.toJson();

      expect(jsonMap['product_name'], "Straw");
      expect(jsonMap['product_type'], "Straw");
      expect(jsonMap['quantity'], 150);
      expect(jsonMap.containsKey('id'), false); // We don't send ID in POST/PUT typically in the body if it's new
    });
  });
}
