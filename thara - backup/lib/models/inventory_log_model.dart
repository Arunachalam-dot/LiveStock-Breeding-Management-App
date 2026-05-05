import 'package:flutter/material.dart';

/// Model for inventory change logs
class InventoryLog {
  final int? id;
  final int? inventoryItemId;
  final String productName;
  final String? productType;
  final String actionType; // CREATE, UPDATE, DELETE, ADD_QUANTITY
  final int? oldQuantity;
  final int? newQuantity;
  final int? quantityChanged;
  final String changedByUserId;
  final String? changedByUserName;
  final String? notes;
  final DateTime timestamp;

  InventoryLog({
    this.id,
    this.inventoryItemId,
    required this.productName,
    this.productType,
    required this.actionType,
    this.oldQuantity,
    this.newQuantity,
    this.quantityChanged,
    required this.changedByUserId,
    this.changedByUserName,
    this.notes,
    required this.timestamp,
  });

  factory InventoryLog.fromJson(Map<String, dynamic> json) {
    return InventoryLog(
      id: json['id'] as int?,
      inventoryItemId: json['inventory_item_id'] as int?,
      productName: json['product_name'] as String? ?? 'Unknown Product',
      productType: json['product_type'] as String?,
      actionType: json['action_type'] as String? ?? 'UNKNOWN',
      oldQuantity: json['old_quantity'] as int?,
      newQuantity: json['new_quantity'] as int?,
      quantityChanged: json['quantity_changed'] as int?,
      changedByUserId: json['changed_by_user_id'] as String? ?? 'unknown',
      changedByUserName: json['changed_by_user_name'] as String?,
      notes: json['notes'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventory_item_id': inventoryItemId,
      'product_name': productName,
      'product_type': productType,
      'action_type': actionType,
      'old_quantity': oldQuantity,
      'new_quantity': newQuantity,
      'quantity_changed': quantityChanged,
      'changed_by_user_id': changedByUserId,
      'changed_by_user_name': changedByUserName,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Get a human-readable description of the action
  String getActionDescription() {
    switch (actionType) {
      case 'CREATE':
        return 'Created with ${newQuantity ?? 0} items';
      case 'UPDATE':
        final changed = quantityChanged ?? 0;
        if (changed > 0) {
          return 'Increased by $changed items';
        } else if (changed < 0) {
          return 'Decreased by ${changed.abs()} items';
        } else {
          return 'Updated (no quantity change)';
        }
      case 'DELETE':
        return 'Deleted (${oldQuantity ?? 0} items removed)';
      case 'ADD_QUANTITY':
        return 'Added ${quantityChanged ?? 0} items';
      default:
        return 'Unknown action';
    }
  }

  /// Get color for the action type
  Color getActionColor() {
    switch (actionType) {
      case 'CREATE':
        return const Color(0xFF66BB6A); // Green
      case 'UPDATE':
        final changed = quantityChanged ?? 0;
        return changed >= 0
            ? const Color(0xFF42A5F5) // Blue
            : const Color(0xFFFFA726); // Orange
      case 'DELETE':
        return const Color(0xFFEF5350); // Red
      case 'ADD_QUANTITY':
        return const Color(0xFF66BB6A); // Green
      default:
        return Colors.grey;
    }
  }

  /// Get icon for the action type
  IconData getActionIcon() {
    switch (actionType) {
      case 'CREATE':
        return Icons.add_circle_outline;
      case 'UPDATE':
        final changed = quantityChanged ?? 0;
        return changed >= 0 ? Icons.arrow_upward : Icons.arrow_downward;
      case 'DELETE':
        return Icons.delete_outline;
      case 'ADD_QUANTITY':
        return Icons.add_box_outlined;
      default:
        return Icons.info_outline;
    }
  }
}
