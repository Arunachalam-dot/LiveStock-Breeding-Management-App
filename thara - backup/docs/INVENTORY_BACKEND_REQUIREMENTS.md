# Inventory Management Backend Requirements

## Overview

This document outlines the backend API requirements for implementing inventory quantity addition and comprehensive change logging features in the Thara Livestock Management Application.

---

## 1. NEW API ENDPOINTS REQUIRED

### 1.1 Add Quantity to Existing Inventory Item

**Endpoint**: `PATCH /api/inventory/{id}/add-quantity`

**Purpose**: Increment the quantity of an existing inventory item without replacing the total.

**Request Headers**:
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "quantity_to_add": 50,
  "notes": "Restocked from supplier XYZ" // Optional
}
```

**Response (Success - 200 OK)**:
```json
{
  "success": true,
  "message": "Quantity added successfully",
  "data": {
    "id": 123,
    "product_name": "Semen Straw - Holstein",
    "product_type": "Jersey",
    "quantity": 150,  // Updated total (was 100, added 50)
    "profile_id": "user-uuid",
    "updated_at": "2026-02-24T10:30:00Z"
  }
}
```

**Response (Error - 404 Not Found)**:
```json
{
  "success": false,
  "message": "Inventory item not found"
}
```

**Response (Error - 400 Bad Request)**:
```json
{
  "success": false,
  "message": "Invalid quantity value"
}
```

---

### 1.2 Get Inventory Change Logs

**Endpoint**: `GET /api/inventory/logs`

**Purpose**: Retrieve all inventory change logs for the authenticated user.

**Request Headers**:
```
Authorization: Bearer {token}
```

**Query Parameters**:
- `inventory_item_id` (optional): Filter logs for a specific inventory item
- `action_type` (optional): Filter by action type (CREATE, UPDATE, DELETE, ADD_QUANTITY)
- `start_date` (optional): Filter logs from this date (ISO 8601)
- `end_date` (optional): Filter logs to this date (ISO 8601)
- `limit` (optional): Number of records to return (default: 50)
- `offset` (optional): Pagination offset (default: 0)

**Example Request**:
```
GET /api/inventory/logs?inventory_item_id=123&limit=20&offset=0
```

**Response (Success - 200 OK)**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "inventory_item_id": 123,
      "product_name": "Semen Straw - Holstein",
      "action_type": "ADD_QUANTITY",
      "old_quantity": 100,
      "new_quantity": 150,
      "quantity_changed": 50,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": "Restocked from supplier XYZ",
      "timestamp": "2026-02-24T10:30:00Z"
    },
    {
      "id": 2,
      "inventory_item_id": 123,
      "product_name": "Semen Straw - Holstein",
      "action_type": "UPDATE",
      "old_quantity": 80,
      "new_quantity": 100,
      "quantity_changed": 20,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": null,
      "timestamp": "2026-02-20T14:15:00Z"
    },
    {
      "id": 3,
      "inventory_item_id": 124,
      "product_name": "Semen Straw - Jersey",
      "action_type": "CREATE",
      "old_quantity": null,
      "new_quantity": 50,
      "quantity_changed": 50,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": "Initial stock",
      "timestamp": "2026-02-15T09:00:00Z"
    },
    {
      "id": 4,
      "inventory_item_id": 125,
      "product_name": "Semen Straw - HF Cross",
      "action_type": "DELETE",
      "old_quantity": 30,
      "new_quantity": null,
      "quantity_changed": -30,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": "Expired stock removed",
      "timestamp": "2026-02-10T16:45:00Z"
    }
  ],
  "pagination": {
    "total": 45,
    "limit": 20,
    "offset": 0,
    "has_more": true
  }
}
```

---

### 1.3 Get Logs for Specific Inventory Item

**Endpoint**: `GET /api/inventory/{id}/logs`

**Purpose**: Retrieve change history for a specific inventory item.

**Request Headers**:
```
Authorization: Bearer {token}
```

**Response**: Same structure as 1.2 but filtered to the specific item.

---

## 2. AUTOMATIC LOGGING REQUIREMENTS

### 2.1 Backend Must Automatically Log All Inventory Changes

The backend should create log entries automatically whenever:

1. **CREATE**: A new inventory item is added
   - `action_type`: "CREATE"
   - `old_quantity`: null
   - `new_quantity`: quantity value from creation
   - `quantity_changed`: new_quantity

2. **UPDATE**: An inventory item is updated (via existing PUT endpoint)
   - `action_type`: "UPDATE"
   - `old_quantity`: previous quantity value
   - `new_quantity`: updated quantity value
   - `quantity_changed`: new_quantity - old_quantity

3. **DELETE**: An inventory item is deleted
   - `action_type`: "DELETE"
   - `old_quantity`: quantity before deletion
   - `new_quantity`: null
   - `quantity_changed`: -old_quantity

4. **ADD_QUANTITY**: Quantity is incremented (via new PATCH endpoint)
   - `action_type`: "ADD_QUANTITY"
   - `old_quantity`: quantity before addition
   - `new_quantity`: quantity after addition
   - `quantity_changed`: quantity_to_add value

### 2.2 Required Log Fields

Each log entry must contain:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | Integer | Yes | Unique log entry ID |
| `inventory_item_id` | Integer | Yes | Reference to inventory item (nullable if deleted) |
| `product_name` | String | Yes | Snapshot of product name at time of change |
| `product_type` | String | No | Snapshot of product type at time of change |
| `action_type` | Enum | Yes | CREATE, UPDATE, DELETE, ADD_QUANTITY |
| `old_quantity` | Integer | No | Quantity before change (null for CREATE) |
| `new_quantity` | Integer | No | Quantity after change (null for DELETE) |
| `quantity_changed` | Integer | Yes | Net change in quantity (positive or negative) |
| `changed_by_user_id` | String | Yes | UUID of user who made the change |
| `changed_by_user_name` | String | No | Name of user (denormalized for quick access) |
| `notes` | String | No | Optional user-provided notes about the change |
| `timestamp` | DateTime | Yes | When the change occurred (ISO 8601) |

### 2.3 Database Schema Suggestion

```sql
CREATE TABLE inventory_logs (
  id SERIAL PRIMARY KEY,
  inventory_item_id INTEGER REFERENCES inventory(id) ON DELETE SET NULL,
  product_name VARCHAR(255) NOT NULL,
  product_type VARCHAR(100),
  action_type VARCHAR(20) NOT NULL CHECK (action_type IN ('CREATE', 'UPDATE', 'DELETE', 'ADD_QUANTITY')),
  old_quantity INTEGER,
  new_quantity INTEGER,
  quantity_changed INTEGER NOT NULL,
  changed_by_user_id UUID NOT NULL REFERENCES users(id),
  changed_by_user_name VARCHAR(255),
  notes TEXT,
  timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  INDEX idx_inventory_item_id (inventory_item_id),
  INDEX idx_changed_by_user_id (changed_by_user_id),
  INDEX idx_timestamp (timestamp DESC),
  INDEX idx_action_type (action_type)
);
```

---

## 3. UPDATED ENDPOINTS (EXISTING)

### 3.1 Modify Existing POST /api/inventory

**Current Behavior**: Creates a new inventory item.

**Required Change**: Automatically create a log entry with `action_type: "CREATE"`.

### 3.2 Modify Existing PUT /api/inventory/{id}

**Current Behavior**: Updates an inventory item.

**Required Changes**:
1. Capture the old quantity before updating
2. Automatically create a log entry with `action_type: "UPDATE"`
3. Calculate `quantity_changed` as (new_quantity - old_quantity)

### 3.3 Modify Existing DELETE /api/inventory/{id}

**Current Behavior**: Deletes an inventory item.

**Required Changes**:
1. Capture the current quantity before deleting
2. Automatically create a log entry with `action_type: "DELETE"`
3. Set `quantity_changed` to negative of old quantity

---

## 4. BUSINESS LOGIC REQUIREMENTS

### 4.1 Validation Rules

1. **Add Quantity Validation**:
   - `quantity_to_add` must be a positive integer
   - `quantity_to_add` must be greater than 0
   - Final quantity after addition must not exceed a reasonable limit (e.g., 999999)

2. **Log Retention**:
   - Logs should be retained indefinitely for audit purposes
   - Implement soft deletion if needed (do not physically delete log records)

3. **User Authorization**:
   - Users can only add quantity to their own inventory items
   - Users can only view logs for their own inventory items
   - Admin users (if applicable) can view all logs for audit purposes

### 4.2 Concurrency Handling

- Use database transactions to ensure atomic operations
- Implement optimistic locking or row-level locking for quantity updates
- Prevent race conditions when multiple add-quantity requests occur simultaneously

### 4.3 Performance Considerations

- Index the `inventory_logs` table on frequently queried columns (inventory_item_id, timestamp, changed_by_user_id)
- Consider pagination for log retrieval (default 50 records, max 200 per request)
- Implement caching for frequently accessed inventory items

---

## 5. MIGRATION PLAN

### Phase 1: Database Changes
1. Create `inventory_logs` table with indexes
2. Test schema on staging environment

### Phase 2: Backend Implementation
1. Implement `PATCH /api/inventory/{id}/add-quantity` endpoint
2. Implement `GET /api/inventory/logs` endpoint
3. Implement `GET /api/inventory/{id}/logs` endpoint
4. Add automatic logging to existing CREATE/UPDATE/DELETE endpoints

### Phase 3: Testing
1. Unit tests for all new endpoints
2. Integration tests for automatic logging
3. Load testing for concurrent quantity additions
4. Verify log accuracy across all operations

### Phase 4: Deployment
1. Deploy database migrations
2. Deploy backend changes
3. Update API documentation
4. Notify frontend team of new endpoints

---

## 6. EXAMPLE USE CASES

### Use Case 1: User Adds 50 Straws to Inventory

**Request**:
```
PATCH /api/inventory/123/add-quantity
{
  "quantity_to_add": 50,
  "notes": "Received shipment from supplier ABC"
}
```

**Backend Actions**:
1. Verify user owns inventory item 123
2. Fetch current quantity (e.g., 100)
3. Add 50 to current quantity (new total: 150)
4. Update inventory item quantity to 150
5. Create log entry:
   ```json
   {
     "inventory_item_id": 123,
     "product_name": "Semen Straw - Holstein",
     "action_type": "ADD_QUANTITY",
     "old_quantity": 100,
     "new_quantity": 150,
     "quantity_changed": 50,
     "changed_by_user_id": "user-uuid",
     "notes": "Received shipment from supplier ABC"
   }
   ```
6. Return updated inventory item

### Use Case 2: User Views Change History

**Request**:
```
GET /api/inventory/logs?limit=10&offset=0
```

**Backend Actions**:
1. Fetch latest 10 log entries for authenticated user's inventory items
2. Return logs sorted by timestamp (most recent first)

### Use Case 3: User Deletes Expired Stock

**Request**:
```
DELETE /api/inventory/125
```

**Backend Actions**:
1. Verify user owns inventory item 125
2. Fetch current details (quantity: 30, product_name: "Semen Straw - Jersey")
3. Delete inventory item
4. Create log entry:
   ```json
   {
     "inventory_item_id": 125,
     "product_name": "Semen Straw - Jersey",
     "action_type": "DELETE",
     "old_quantity": 30,
     "new_quantity": null,
     "quantity_changed": -30,
     "changed_by_user_id": "user-uuid",
     "notes": null
   }
   ```

---

## 7. SECURITY CONSIDERATIONS

1. **Authentication**: All endpoints require valid JWT token
2. **Authorization**: Users can only access their own inventory and logs
3. **Input Validation**: Validate all input parameters (quantity, notes length)
4. **SQL Injection Prevention**: Use parameterized queries
5. **Rate Limiting**: Implement rate limiting on add-quantity endpoint to prevent abuse
6. **Audit Trail**: Logs are immutable - no updates or deletions allowed (insert-only)

---

## 8. API RESPONSE STANDARDS

All endpoints should follow consistent response format:

**Success Response**:
```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": { /* response data */ }
}
```

**Error Response**:
```json
{
  "success": false,
  "message": "Human-readable error message",
  "error_code": "INVENTORY_NOT_FOUND",
  "details": { /* additional error context */ }
}
```

---

## 9. FRONTEND INTEGRATION NOTES

Once backend is ready, frontend will:
1. Add "Add Quantity" button/action in inventory list
2. Show bottom sheet/dialog for quantity input
3. Display change logs in a separate screen/tab
4. Show recent change indicators on inventory items
5. Allow filtering and searching of logs

---

## 10. TIMELINE ESTIMATE

- Database schema creation: 1 day
- New endpoint implementation: 2-3 days
- Automatic logging integration: 2 days
- Testing and bug fixes: 2-3 days
- **Total**: 7-9 days

---

## QUESTIONS FOR BACKEND TEAM

1. Does the current database support triggers for automatic logging, or should this be implemented in application code?
2. What is the preferred approach for handling concurrent quantity updates?
3. Should admin users have access to all logs across all users for system-wide auditing?
4. Is there a maximum quantity limit per inventory item?
5. Should logs be exported for external audit/compliance tools?
6. What is the retention policy for deleted inventory items in logs?

---

**Document Version**: 1.0
**Created**: 2026-02-24
**Last Updated**: 2026-02-24
**Author**: Frontend Development Team
