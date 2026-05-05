# AI Timeline Enhancement - Implementation Plan

## Overview
Enhance the AI timeline for animals to track and manage AI, Oestrus cycle, Pregnancy Diagnosis, and Calving Period with conditional status updates and repeat cycle handling.

---

## Requirements Breakdown

### 1. Timeline Fields After AI is Done
- ✅ Date of AI (already exists: `dateOfAI`)
- ✅ Oestrus Cycle (already exists: `oestrusFromDate`, `oestrusToDate`)
- ✅ Pregnancy Diagnosis (already exists: `diagnosisDate`)
- ✅ Calving Period (already exists: `calvingFromDate`, `calvingToDate`, `endDate`)

**Action**: Enhance visual display of these phases in timeline

### 2. Update Status Button Logic
**Current**: Shows "Update Status" for "inseminated", "failed", "failure" status
**New**: Add date validation

```dart
// Enable "Update Status" only if:
// 1. Status is "inseminated" (pending diagnosis)
// 2. Current date >= diagnosisDate
// 3. Status not already "success" or "pregnant"
```

**Implementation**:
- Check current date against `diagnosisDate`
- Show disabled button with countdown if diagnosis date not reached
- Enable button after diagnosis date

### 3. Handling Repeat Oestrus Cycle

**Scenario**: Animal reaches Oestrus Cycle date

**Flow**:
```
Day 1: AI Done → Status: "Inseminated"
Day 21-23: Oestrus Cycle Window
  ↓
  If farmer reports "In Heat":
    ↓
    1. Mark previous AI as "Failed"
    2. Update status_update_date
    3. Enable "Add New AI" button
    ↓
    New AI performed
    ↓
    New AI record created with fresh timeline
```

**UI Changes**:
- Add "Report Heat" button during oestrus window (days 21-23)
- Button only shows if:
  - Current date is within oestrus window
  - Current status is "Inseminated"
  - No status update has been done yet
- When "Report Heat" clicked:
  - Show confirmation dialog
  - Update current AI to "Failed"
  - Show "Add New AI" button
  - Create new AI record with attempt number incremented

### 4. Consistency & Integration

**Validation Rules**:
- Cannot add new AI if previous AI is still "Inseminated" and not failed
- Cannot mark as "Failed" manually before oestrus date
- Cannot mark as "Success/Pregnant" before diagnosis date
- Attempt number increments only after actual failure

**Timeline Display**:
- Show all phases with date ranges
- Color coding by status
- Visual indicators for current phase
- Countdown timers for upcoming phases

---

## Implementation Steps

### Phase 1: Timeline Visual Enhancement
**File**: `lib/widgets/ai_timeline_widget.dart`

1. Update `AIPhaseIndicator` to show all phases
2. Add phase status indicators (completed, current, upcoming)
3. Add countdown timers for upcoming phases
4. Improve date display with ranges

### Phase 2: Status Update Logic
**File**: `lib/widgets/ai_timeline_widget.dart`

1. Add date validation for "Update Status" button
2. Show disabled state with reason if date not reached
3. Add countdown to diagnosis date
4. Update button logic in `_buildEventCard`

### Phase 3: Oestrus Cycle Handler
**File**: `lib/widgets/ai_timeline_widget.dart`

1. Add "Report Heat" button for oestrus window
2. Calculate if current date is in oestrus window
3. Create confirmation dialog for heat reporting
4. Update AI status to "Failed" when heat reported
5. Show "Add New AI" button after heat reported

### Phase 4: New AI After Failure
**File**: `lib/widgets/ai_details_bottom_sheet.dart`

1. Add context parameter to know if this is repeat AI
2. Auto-increment attempt number
3. Pre-fill relevant data from previous AI
4. Validate against overlapping dates

### Phase 5: Backend Integration
**File**: `lib/services/farmer_service.dart`

1. Add endpoint to update AI status
2. Add endpoint to report heat
3. Ensure proper status transitions
4. Update change logs

---

## Date Calculations

### Oestrus Cycle Window
```dart
// Oestrus typically occurs 21 days after AI
// Window: Day 18-24 (6-day window for safety)
final oestrusFromDate = dateOfAI.add(Duration(days: 18));
final oestrusToDate = dateOfAI.add(Duration(days: 24));

// Check if today is in oestrus window
final now = DateTime.now();
final inOestrusWindow = now.isAfter(oestrusFromDate) && now.isBefore(oestrusToDate);
```

### Pregnancy Diagnosis Date
```dart
// Diagnosis typically done at 60, 90, or 120 days
// User selects diagnosis interval in AI form
final diagnosisDate = dateOfAI.add(Duration(days: diagnosisInterval));

// Check if diagnosis date reached
final canDiagnose = DateTime.now().isAfter(diagnosisDate);
```

### Calving Period
```dart
// Species-specific gestation periods:
// Cow: 283 days (9 months)
// Buffalo: 310 days
// Sheep: 147 days (5 months)
// Goat: 150 days (5 months)

final calvingStartDate = dateOfAI.add(Duration(days: gestationDays - 7));
final calvingEndDate = dateOfAI.add(Duration(days: gestationDays + 7));
```

---

## UI Components to Create

### 1. Enhanced Phase Indicator
```dart
Widget _buildEnhancedPhaseIndicator(AIRecord record) {
  return Column(
    children: [
      _buildPhase('AI Done', record.dateOfAI, isComplete: true),
      _buildPhase('Oestrus Cycle', record.oestrusFromDate,
        isComplete: isOestrusComplete(),
        isCurrent: isInOestrusWindow()),
      _buildPhase('Pregnancy Diagnosis', record.diagnosisDate,
        isComplete: isDiagnosisComplete(),
        isCurrent: canDiagnose()),
      _buildPhase('Calving Period', record.calvingFromDate,
        isComplete: isCalvingComplete(),
        isCurrent: isInCalvingWindow()),
    ],
  );
}
```

### 2. Report Heat Button
```dart
Widget _buildReportHeatButton(AIRecord record) {
  if (!_shouldShowReportHeat(record)) return SizedBox.shrink();

  return ElevatedButton(
    onPressed: () => _showReportHeatDialog(record),
    child: Text('Report Heat'),
  );
}

bool _shouldShowReportHeat(AIRecord record) {
  // Show only if:
  // 1. Status is "Inseminated"
  // 2. Current date is in oestrus window
  // 3. No status update done yet
  return record.status.toLowerCase() == 'inseminated' &&
         _isInOestrusWindow(record) &&
         record.statusUpdateDate == null;
}
```

### 3. Status Update with Validation
```dart
Widget _buildUpdateStatusButton(AIRecord record) {
  final canUpdate = _canUpdateStatus(record);
  final daysUntilDiagnosis = _daysUntilDiagnosis(record);

  return ElevatedButton(
    onPressed: canUpdate ? () => _openStatusUpdate(record) : null,
    child: Text(
      canUpdate
        ? 'Update Status'
        : 'Available in $daysUntilDiagnosis days'
    ),
  );
}

bool _canUpdateStatus(AIRecord record) {
  // Can update if diagnosis date has passed
  return DateTime.now().isAfter(record.diagnosisDate);
}
```

---

## Status Transitions

### Valid Transitions
```
Inseminated → Failed (via "Report Heat" or manual after diagnosis)
Inseminated → Success (after diagnosis date)
Success → Pregnant (confirmation)
Failed → [New AI Record Created]
```

### Invalid Transitions
```
❌ Inseminated → Failed (before oestrus date, unless heat reported)
❌ Inseminated → Success (before diagnosis date)
❌ Success → Failed (cannot revert success)
❌ Pregnant → any other status
```

---

## Error Handling

### Validation Messages
- "Cannot update status before diagnosis date (DD/MM/YYYY)"
- "Cannot add new AI while previous AI is pending"
- "Oestrus cycle reporting is only available during heat window"
- "Please complete current AI cycle before starting new one"

### Edge Cases
- Multiple AIs on same day → Prevent
- Overlapping AI records → Validate dates
- Status update without diagnosis date → Use default 60 days
- Missing oestrus dates → Calculate from AI date

---

## Testing Checklist

### Scenario 1: Normal AI Success
- [ ] Perform AI
- [ ] Timeline shows all phases
- [ ] Update Status disabled until diagnosis date
- [ ] After diagnosis date, can mark as Success
- [ ] Timeline updates to show Success

### Scenario 2: AI Failure via Oestrus
- [ ] Perform AI
- [ ] Wait for oestrus window (Day 18-24)
- [ ] "Report Heat" button appears
- [ ] Click "Report Heat"
- [ ] Previous AI marked as Failed
- [ ] Can add new AI
- [ ] New AI increments attempt number
- [ ] Timeline shows both AIs

### Scenario 3: AI Failure via Diagnosis
- [ ] Perform AI
- [ ] Wait until diagnosis date
- [ ] "Update Status" enabled
- [ ] Mark as Failed via status update
- [ ] Timeline shows Failed status
- [ ] Can add new AI

### Scenario 4: Date Validations
- [ ] Cannot update status before diagnosis date
- [ ] Cannot report heat outside oestrus window
- [ ] Cannot add overlapping AI records
- [ ] All dates validated correctly

---

## Backend Requirements

### New Endpoints Needed

#### 1. Report Heat
```
POST /api/ai-records/{id}/report-heat
Authorization: Bearer {token}

Response:
{
  "success": true,
  "message": "Heat reported, AI marked as failed",
  "data": {
    "ai_id": "123",
    "status": "Failed",
    "status_update_date": "2026-02-24T10:30:00Z"
  }
}
```

#### 2. Get AI Timeline
```
GET /api/animals/{id}/ai-timeline
Authorization: Bearer {token}

Response:
{
  "success": true,
  "data": [
    {
      "ai_id": "123",
      "attempt_number": 1,
      "date_of_ai": "2026-01-01",
      "status": "Failed",
      "phases": {
        "oestrus": {"from": "2026-01-19", "to": "2026-01-25"},
        "diagnosis": {"date": "2026-03-01"},
        "calving": {"from": "2026-10-01", "to": "2026-10-15"}
      }
    }
  ]
}
```

---

## Files to Modify

1. **lib/widgets/ai_timeline_widget.dart** - Main timeline display
2. **lib/widgets/ai_details_bottom_sheet.dart** - AI form
3. **lib/widgets/ai_status_update_sheet.dart** - Status update form
4. **lib/models/farmer_models.dart** - AIRecord model enhancements
5. **lib/services/farmer_service.dart** - API calls
6. **lib/widgets/ai_phase_indicator.dart** - Already exists, enhance it

---

## Timeline

- **Phase 1**: 2-3 hours (Visual enhancement)
- **Phase 2**: 1-2 hours (Status update logic)
- **Phase 3**: 2-3 hours (Oestrus handler)
- **Phase 4**: 1-2 hours (New AI after failure)
- **Phase 5**: 1 hour (Backend integration)

**Total**: 7-11 hours of development

---

**Status**: Ready to implement
**Priority**: High
**Complexity**: Medium-High
