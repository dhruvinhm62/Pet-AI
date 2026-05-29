# Notification Schedule Timezone Analysis

## Current Implementation

### Time Format Being Sent
In `lib/widgets/notification_item.dart` (line 282):
```dart
final timeString = '${hour.toString().padLeft(2, '0')}:00';
// Example: "09:00" - NO timezone information
```

### Payload Structure
```dart
{
  "frequency": "daily" | "weekly" | "monthly" | "annually" | "once",
  "frequencyDetails": {
    "time": "09:00",  // ⚠️ Plain time string, no timezone
    // Optional fields based on frequency:
    // "dayOfWeek": 0-6 (for weekly)
    // "date": "MM-DD" (for annually)
    // "day": 1-31 (for monthly)
  },
  "is_enabled": true
}
```

### Inconsistency Found
- **Creating new notification** (`notification_controller.dart:139`):
  - Uses UTC: `'$yearStr-$monthStr-${dayStr}T$hourStr:00:00Z'`
  
- **Updating existing schedule** (`notification_item.dart:282`):
  - Uses plain time string: `'${hour.toString().padLeft(2, '0')}:00'`
  - **No timezone information**

## Issues

1. **No timezone in schedule updates**: The time is sent as local time without indicating whether it's UTC or local time.

2. **Backend interpretation unclear**: Without backend documentation, we don't know if:
   - Backend expects UTC and converts the time
   - Backend expects local time
   - Backend stores as-is and schedules in UTC (causing timezone bugs)

3. **User experience impact**: If backend interprets as UTC:
   - User in Berlin (UTC+1) sets 9:00 AM
   - Backend stores as 9:00 UTC
   - Notification fires at 10:00 AM local time (1 hour late)

## Recommendations

### Option 1: Send timezone offset with time
```dart
// Get user's timezone offset
final offset = DateTime.now().timeZoneOffset;
final offsetHours = offset.inHours;
final offsetMinutes = (offset.inMinutes % 60).abs();
final offsetString = '${offsetHours >= 0 ? '+' : '-'}${offsetHours.abs().toString().padLeft(2, '0')}:${offsetMinutes.toString().padLeft(2, '0')}';

final timeString = '${hour.toString().padLeft(2, '0')}:00$offsetString';
// Example: "09:00+01:00" for UTC+1
```

### Option 2: Convert local time to UTC before sending
```dart
// Convert user's selected local time to UTC
final localDateTime = DateTime(year, month, day, hour);
final utcDateTime = localDateTime.toUtc();
final timeString = '${utcDateTime.hour.toString().padLeft(2, '0')}:${utcDateTime.minute.toString().padLeft(2, '0')}';
// Send UTC time explicitly
frequencyDetails['time'] = timeString;
frequencyDetails['timezone'] = 'UTC'; // Or send timezone name
```

### Option 3: Send full ISO 8601 datetime (if backend supports it)
```dart
// For "once" frequency, send full datetime
if (frequency == 'once') {
  final localDateTime = DateTime(year, month, day, hour);
  frequencyDetails['datetime'] = localDateTime.toUtc().toIso8601String();
  // Example: "2024-01-15T09:00:00Z"
}
```

## Next Steps

1. **Check backend API documentation** to confirm expected timezone format
2. **Test with different timezones** to verify current behavior
3. **Implement timezone handling** based on backend requirements
4. **Add timezone to payload** or convert to UTC before sending

## Files to Update

- `lib/widgets/notification_item.dart` - `_saveSchedule()` method (line 259-321)
- Consider updating `lib/modules/notifications/controllers/notification_controller.dart` for consistency

