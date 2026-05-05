import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:thara/core/constants/api_config.dart';
import 'package:thara/models/inventory_model.dart';
import 'package:thara/services/inventory_service.dart';

// Generate MockClient using Mockito or just create a simple Mock class manually if build_runner is not desired
// For simplicity in this demo without running build_runner, we will extend MockClient from http/testing.dart if available, or just implement Client.
// Since package:http/testing.dart provides MockClient, we can use that if we import it.
// However, standard http package doesn't always export testing.dart directly in 'package:http/http.dart'.
// It's in 'package:http/testing.dart'.

import 'package:http/testing.dart';

void main() {
  group('Inventory Service usage demo', () {
    test('Demonstrate GET, POST, PUT, DELETE flow with Sample JSON', () async {
      print('--- Starting Inventory API Demo ---');

      // 1. Setup Mock Client with User's Sample JSON
      final mockClient = MockClient((request) async {
        print('--> ${request.method} ${request.url}');
        
        if (request.method == 'GET' && request.url.path.endsWith('/inventory/')) {
          final responseBody = '''
          {
              "success": true,
              "count": 1,
              "data": [
                  {
                      "id": 1,
                      "product_name": "Straw",
                      "product_type": "Straw",
                      "quantity": 150,
                      "created_at": "2025-12-08T12:16:45.000Z",
                      "updated_at": "2025-12-08T12:16:45.000Z"
                  }
              ]
          }
          ''';
          print('<-- 200 OK (GET Response)');
          return http.Response(responseBody, 200);
        }

        if (request.method == 'POST' && request.url.path.endsWith('/inventory/')) {
          print('REQ BODY: ${request.body}');
          // Validate request matches sample
          final req = json.decode(request.body);
          if (req['product_name'] == 'Straw' && req['quantity'] == 150) {
             print('<-- 201 Created (Mocked)');
             return http.Response('{"success": true}', 201);
          }
        }

        if (request.method == 'PUT' && request.url.path.contains('/inventory/1/')) {
          print('REQ BODY: ${request.body}');
          print('<-- 200 OK (Updated)');
          return http.Response('{"success": true}', 200);
        }

        if (request.method == 'DELETE' && request.url.path.contains('/inventory/1/')) {
           print('<-- 200 OK (Deleted)');
           return http.Response('{"success": true}', 200);
        }

        return http.Response('Not Found', 404);
      });

      final service = InventoryService(client: mockClient);

      // 2. Demonstrate GET
      print('\n[Action] Fetching Inventory...');
      final items = await service.getInventory();
      print('[Result] Fetched ${items.length} items.');
      print('[Item 1] ${items.first.productName} - ${items.first.quantity}');

      // 3. Demonstrate POST
      print('\n[Action] Adding Inventory Item...');
      final newItem = InventoryItem(
        productName: "Straw",
        productType: "Straw",
        quantity: 150
      );
      final added = await service.addInventory(newItem);
      print('[Result] Item added: $added');

      // 4. Demonstrate PUT
      print('\n[Action] Updating Inventory Item 1...');
      final updated = await service.updateInventory(1, newItem);
      print('[Result] Item updated: $updated');

      // 5. Demonstrate DELETE
      print('\n[Action] Deleting Inventory Item 1...');
      final deleted = await service.deleteInventory(1);
      print('[Result] Item deleted: $deleted');

      print('\n--- Demo Completed Successfully ---');
    });
  });
}
