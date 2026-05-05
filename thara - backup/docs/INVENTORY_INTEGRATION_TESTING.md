# Inventory Management - Integration Testing Guide

## ✅ Frontend-Backend Integration Checklist

### Prerequisites
- Backend server running with all inventory endpoints active
- Flutter app connected to correct API base URL
- User authenticated with valid JWT token
- Test user has some existing inventory items

---

## 1. EXISTING ENDPOINTS (Updated with Auth)

### 1.1 Get Inventory List
**Frontend Call**: `InventoryService().getInventory()`

**Backend Endpoint**: `GET /api/inventory/?profile_id={userId}`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Expected Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "product_name": "Semen Straw - Holstein",
      "product_type": "straw",
      "quantity": 100,
      "profile_id": "user-uuid",
      "created_at": "2026-02-24T10:00:00Z",
      "updated_at": "2026-02-24T10:00:00Z"
    }
  ]
}
```

**UI Test**: Open inventory screen → Should see list of products

---

### 1.2 Add New Inventory Item
**Frontend Call**: `InventoryService().addInventory(item)`

**Backend Endpoint**: `POST /api/inventory/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "product_name": "Semen Straw - Jersey",
  "product_type": "straw",
  "quantity": 50,
  "profile_id": "user-uuid"
}
```

**Expected Response**:
```json
{
  "success": true,
  "message": "Inventory item created successfully",
  "data": { /* created item */ }
}
```

**Backend Should Auto-Log**:
- `action_type`: "CREATE"
- `old_quantity`: null
- `new_quantity`: 50
- `quantity_changed`: 50

**UI Test**: Click "Add List" → Fill form → Save → Item appears in list

---

### 1.3 Update Inventory Item
**Frontend Call**: `InventoryService().updateInventory(id, item)`

**Backend Endpoint**: `PUT /api/inventory/{id}/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "product_name": "Semen Straw - Holstein",
  "product_type": "straw",
  "quantity": 120,
  "profile_id": "user-uuid"
}
```

**Expected Response**:
```json
{
  "success": true,
  "message": "Inventory item updated successfully",
  "data": { /* updated item */ }
}
```

**Backend Should Auto-Log**:
- `action_type`: "UPDATE"
- `old_quantity`: 100
- `new_quantity`: 120
- `quantity_changed`: 20

**UI Test**: Click 3-dot menu → Edit → Change quantity → Save → Item updates

---

### 1.4 Delete Inventory Item
**Frontend Call**: `InventoryService().deleteInventory(id)`

**Backend Endpoint**: `DELETE /api/inventory/{id}/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Expected Response**:
```json
{
  "success": true,
  "message": "Inventory item deleted successfully"
}
```

**Backend Should Auto-Log**:
- `action_type`: "DELETE"
- `old_quantity`: 120
- `new_quantity`: null
- `quantity_changed`: -120

**UI Test**: Click 3-dot menu → Delete → Confirm → Item removed from list

---

## 2. NEW ENDPOINTS (Quantity Addition & Logs)

### 2.1 Add Quantity to Existing Item ⭐ NEW
**Frontend Call**: `InventoryService().addQuantityToInventory(id, quantityToAdd, notes: notes)`

**Backend Endpoint**: `PATCH /api/inventory/{id}/add-quantity/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "quantity_to_add": 50,
  "notes": "Received shipment from supplier ABC"
}
```

**Expected Response**:
```json
{
  "success": true,
  "message": "Quantity added successfully",
  "data": {
    "id": 1,
    "product_name": "Semen Straw - Holstein",
    "product_type": "straw",
    "quantity": 170,  // Was 120, added 50
    "profile_id": "user-uuid",
    "updated_at": "2026-02-24T15:30:00Z"
  }
}
```

**Backend Should Auto-Log**:
- `action_type`: "ADD_QUANTITY"
- `old_quantity`: 120
- `new_quantity`: 170
- `quantity_changed`: 50
- `notes`: "Received shipment from supplier ABC"

**UI Test Steps**:
1. Open inventory screen
2. Click 3-dot menu on any item → "Add Quantity" (green text)
3. Bottom sheet appears with title "Add Quantity - {Product Name}"
4. Enter quantity (e.g., 50)
5. Enter optional notes (e.g., "Restocked from supplier")
6. Click Save
7. Success snackbar: "Added 50 items to {Product Name}" (green background)
8. List refreshes, item shows new total quantity
9. Check logs screen to verify entry was logged

**Error Cases to Test**:
- Invalid quantity (0 or negative) → Should show "Please enter a valid quantity"
- Invalid ID → Should show "Failed to add quantity: Invalid product ID"
- Network error → Should show error message

---

### 2.2 Get All Inventory Logs ⭐ NEW
**Frontend Call**: `InventoryService().getInventoryLogs(actionType: filter, limit: 100)`

**Backend Endpoint**: `GET /api/inventory/logs/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Query Parameters**:
- `limit`: 100 (default: 50)
- `offset`: 0 (default: 0)
- `action_type`: "CREATE" | "UPDATE" | "DELETE" | "ADD_QUANTITY" (optional)
- `inventory_item_id`: {id} (optional)
- `start_date`: ISO 8601 date (optional)
- `end_date`: ISO 8601 date (optional)

**Example Request**:
```
GET /api/inventory/logs/?limit=100&offset=0&action_type=ADD_QUANTITY
```

**Expected Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "inventory_item_id": 1,
      "product_name": "Semen Straw - Holstein",
      "product_type": "straw",
      "action_type": "ADD_QUANTITY",
      "old_quantity": 120,
      "new_quantity": 170,
      "quantity_changed": 50,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": "Received shipment from supplier ABC",
      "timestamp": "2026-02-24T15:30:00Z"
    },
    {
      "id": 2,
      "inventory_item_id": 1,
      "product_name": "Semen Straw - Holstein",
      "product_type": "straw",
      "action_type": "UPDATE",
      "old_quantity": 100,
      "new_quantity": 120,
      "quantity_changed": 20,
      "changed_by_user_id": "user-uuid",
      "changed_by_user_name": "Dr. John Doe",
      "notes": null,
      "timestamp": "2026-02-24T14:00:00Z"
    }
  ],
  "pagination": {
    "total": 45,
    "limit": 100,
    "offset": 0,
    "has_more": false
  }
}
```

**UI Test Steps**:
1. Open inventory screen
2. Click history icon (top-right in app bar)
3. Logs screen opens with title "Inventory Change Logs"
4. See filter chips: All, CREATE, UPDATE, DELETE, ADD_QUANTITY
5. Verify logs are displayed as cards sorted by timestamp (newest first)
6. Click filter chips to filter by action type
7. Verify filtered logs update correctly

**Log Card Display Verification**:
- Action badge with correct color and icon
- Product name in bold
- Product type (if available)
- Action description (e.g., "Added 50 items")
- Old → New quantity chips
- Timestamp (e.g., "Feb 24, 2026 - 03:30 PM")
- Notes in blue box (if available)
- Changed by user name (if available)

**Color Coding Verification**:
- CREATE: Green badge (#66BB6A)
- ADD_QUANTITY: Green badge (#66BB6A)
- UPDATE: Blue badge (#42A5F5) if increased, Orange (#FFA726) if decreased
- DELETE: Red badge (#EF5350)

---

### 2.3 Get Logs for Specific Item ⭐ NEW
**Frontend Call**: `InventoryService().getInventoryItemLogs(inventoryItemId)`

**Backend Endpoint**: `GET /api/inventory/{id}/logs/`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Expected Response**: Same structure as 2.2 but filtered to specific item

**UI Test**: This endpoint is available for future "View Item History" feature

---

## 3. FIELD MAPPING VERIFICATION

Ensure backend response fields match frontend model expectations:

### InventoryLog Model (lib/models/inventory_log_model.dart)

| Frontend Field | Backend Field | Type | Required |
|----------------|---------------|------|----------|
| `id` | `id` | int | Yes |
| `inventoryItemId` | `inventory_item_id` | int | Yes |
| `productName` | `product_name` | String | Yes |
| `productType` | `product_type` | String? | No |
| `actionType` | `action_type` | String | Yes |
| `oldQuantity` | `old_quantity` | int? | No |
| `newQuantity` | `new_quantity` | int? | No |
| `quantityChanged` | `quantity_changed` | int | Yes |
| `changedByUserId` | `changed_by_user_id` | String | Yes |
| `changedByUserName` | `changed_by_user_name` | String? | No |
| `notes` | `notes` | String? | No |
| `timestamp` | `timestamp` | DateTime | Yes |

---

## 4. COMPREHENSIVE TEST SCENARIOS

### Scenario 1: Complete Add Quantity Flow
1. **Setup**: User has inventory item with quantity 100
2. **Action**: Add 50 items with note "Supplier delivery"
3. **Verify**:
   - Item quantity updates to 150
   - Success message appears
   - Log entry created with:
     - action_type: "ADD_QUANTITY"
     - old_quantity: 100
     - new_quantity: 150
     - quantity_changed: 50
     - notes: "Supplier delivery"
     - timestamp: current time
     - changed_by_user_id: current user
     - changed_by_user_name: current user name

### Scenario 2: Multiple Operations on Same Item
1. Create item with quantity 50 → Log: CREATE
2. Edit to quantity 75 → Log: UPDATE (+25)
3. Add 25 more → Log: ADD_QUANTITY (+25)
4. Edit to quantity 80 → Log: UPDATE (+5)
5. Delete item → Log: DELETE (-80)
6. **Verify**: All 5 log entries appear correctly in logs screen

### Scenario 3: Filter and Search
1. Create multiple items with different action types
2. Open logs screen
3. Filter by "ADD_QUANTITY" → Only add quantity logs show
4. Filter by "CREATE" → Only creation logs show
5. Filter by "All" → All logs show

### Scenario 4: Concurrent Operations
1. Add quantity to item A
2. Immediately add quantity to item B
3. **Verify**: Both operations succeed without race conditions
4. **Verify**: Both logs are created with correct timestamps

### Scenario 5: Error Handling
1. Try adding quantity with invalid ID → Graceful error
2. Try adding negative quantity → Validation error
3. Try loading logs when backend is down → Error message displays
4. **Verify**: App doesn't crash, user sees meaningful error

---

## 5. AUTHENTICATION & SECURITY TESTS

### 5.1 Valid Token
- All requests include `Authorization: Bearer {token}` header
- Backend validates token successfully
- Operations complete normally

### 5.2 Invalid Token
- Remove or corrupt auth token
- Try any inventory operation
- **Expected**: Backend returns 401 Unauthorized
- **Expected**: App shows login prompt or error message

### 5.3 Expired Token
- Use expired JWT token
- Try any inventory operation
- **Expected**: Backend returns 401 Unauthorized
- **Expected**: App refreshes token or redirects to login

### 5.4 No Token
- Remove token from SharedPreferences
- Try any inventory operation
- **Expected**: Backend returns 401 Unauthorized
- **Expected**: App redirects to login

---

## 6. PERFORMANCE TESTS

### 6.1 Large Dataset
- Create 100+ inventory items
- Add quantity to multiple items
- Open logs screen
- **Verify**:
  - List loads within 2 seconds
  - Pagination works correctly
  - Scrolling is smooth
  - No memory leaks

### 6.2 Network Latency
- Simulate slow network (500ms delay)
- Perform add quantity operation
- **Verify**:
  - Loading indicator shows
  - User can't double-submit
  - Success/error message appears after operation completes

---

## 7. BACKEND VERIFICATION POINTS

After each operation, verify in backend logs/database:

### After Create:
```sql
SELECT * FROM inventory_logs
WHERE action_type = 'CREATE'
  AND inventory_item_id = {id}
ORDER BY timestamp DESC LIMIT 1;
```
Expected: 1 row with `new_quantity` = created quantity

### After Add Quantity:
```sql
SELECT * FROM inventory_logs
WHERE action_type = 'ADD_QUANTITY'
  AND inventory_item_id = {id}
ORDER BY timestamp DESC LIMIT 1;
```
Expected: 1 row with `quantity_changed` = amount added

### After Update:
```sql
SELECT * FROM inventory_logs
WHERE action_type = 'UPDATE'
  AND inventory_item_id = {id}
ORDER BY timestamp DESC LIMIT 1;
```
Expected: 1 row with correct old/new quantities

### After Delete:
```sql
SELECT * FROM inventory_logs
WHERE action_type = 'DELETE'
  AND inventory_item_id = {id}
ORDER BY timestamp DESC LIMIT 1;
```
Expected: 1 row with `new_quantity` = null

---

## 8. COMMON ISSUES & TROUBLESHOOTING

### Issue: "Failed to add quantity"
**Check**:
- Backend endpoint is running
- Auth token is valid
- Inventory item ID exists
- quantity_to_add is positive integer

### Issue: "No logs displayed"
**Check**:
- Backend `/inventory/logs/` endpoint is working
- Auth token is valid
- User has performed some operations
- Response format matches expected structure

### Issue: "401 Unauthorized"
**Check**:
- Auth token in SharedPreferences
- Token hasn't expired
- Backend `/protect` middleware is configured correctly

### Issue: "Logs not created automatically"
**Check**:
- Backend event dispatchers are properly implemented
- Transaction commits successfully
- Logging service doesn't have errors
- Database has inventory_logs table

---

## 9. SIGN-OFF CHECKLIST

### Frontend ✅
- [x] All API calls include authentication headers
- [x] InventoryService has all 3 new methods
- [x] Add Quantity UI implemented
- [x] Logs screen implemented with filtering
- [x] Error handling for all operations
- [x] Success/error messages display correctly
- [x] Loading indicators work

### Backend ✅ (Your Confirmation)
- [ ] PATCH /api/inventory/:id/add-quantity endpoint working
- [ ] GET /api/inventory/logs endpoint working
- [ ] GET /api/inventory/:id/logs endpoint working
- [ ] Automatic logging on CREATE
- [ ] Automatic logging on UPDATE
- [ ] Automatic logging on DELETE
- [ ] Automatic logging on ADD_QUANTITY
- [ ] All endpoints require authentication
- [ ] Transactions are atomic
- [ ] inventory_logs table exists with all fields

### Integration ✅
- [ ] Add quantity flow works end-to-end
- [ ] Logs display correctly in UI
- [ ] All automatic logging works
- [ ] Authentication works for all endpoints
- [ ] Error handling works correctly
- [ ] No race conditions or data corruption

---

## 10. NEXT STEPS AFTER TESTING

Once all tests pass:
1. ✅ Mark backend endpoints as production-ready
2. ✅ Update API documentation with new endpoints
3. ✅ Train users on new "Add Quantity" feature
4. ✅ Train users on viewing change logs
5. ✅ Monitor backend logs for errors in first week
6. ✅ Gather user feedback on UX
7. ✅ Consider adding export logs feature if needed

---

**Document Version**: 1.0
**Last Updated**: 2026-02-24
**Status**: Ready for Integration Testing
