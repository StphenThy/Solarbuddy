# Login Streak Feature Setup

## Overview
The login streak feature tracks consecutive days a user logs into the app and displays their current streak and best streak on the dashboard.

## Database Setup

### Step 1: Run the Migration
Execute the SQL migration to add the required columns to your Supabase database:

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Open the file: `database/add_login_streak_columns.sql`
4. Copy and paste the SQL code
5. Click **Run** to execute the migration

This will add three new columns to the `user_profiles` table:
- `login_streak` (INTEGER) - Current consecutive login days
- `longest_streak` (INTEGER) - Best streak ever achieved
- `last_login_date` (TIMESTAMP) - Last login date for streak calculation

### Step 2: Verify the Migration
Check that the columns were added successfully:

```sql
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'user_profiles'
AND column_name IN ('login_streak', 'longest_streak', 'last_login_date');
```

## How It Works

### Streak Calculation Logic

1. **First Login Ever**: Sets streak to 1
2. **Same Day Login**: No change to streak (doesn't count as a new day)
3. **Consecutive Day**: Increments streak by 1
4. **Missed Day(s)**: Resets streak to 1

### Example Timeline

| Day | Login | Current Streak | Longest Streak | Notes |
|-----|-------|----------------|----------------|-------|
| Mon | ✅ | 1 | 1 | First login |
| Tue | ✅ | 2 | 2 | Consecutive day |
| Wed | ✅ | 3 | 3 | Consecutive day |
| Thu | ❌ | - | 3 | Missed a day |
| Fri | ✅ | 1 | 3 | Streak reset, but longest is preserved |
| Sat | ✅ | 2 | 3 | Building streak again |

### Features

✅ **Automatic Tracking**: Streak updates automatically on each app launch
✅ **Celebration Notification**: Shows a snackbar when streak increases (after day 1)
✅ **Best Streak Display**: Shows longest streak achieved if different from current
✅ **Supabase Integration**: Data persists across devices
✅ **Smart Logic**: Same-day logins don't count multiple times

### Dashboard Display

The dashboard shows:
- 🔥 Current streak: "X Day Streak"
- 📝 Motivational text: "Login daily to keep it going!"
- 🏆 Best streak: "Best: X days" (if applicable)

### User Experience

**Day 1 (New User)**:
```
1 Day Streak
Start your journey today!
```

**Day 5 (Active User)**:
```
5 Day Streak
Login daily to keep it going! 🔥
```

**Day 3 (After Breaking 7-Day Streak)**:
```
3 Day Streak
Login daily to keep it going! 🔥
Best: 7 days 🏆
```

## Code Components

### Files Modified

1. **`lib/services/user_profile_service.dart`**
   - `updateLoginStreak()` - Updates streak on login
   - `getLoginStreak()` - Retrieves current streak data

2. **`lib/dashboard_screen.dart`**
   - `_updateLoginStreak()` - Called on dashboard init
   - Shows celebration snackbar for new streaks
   - Displays streak in achievements section

3. **`database/add_login_streak_columns.sql`**
   - Migration script for database setup

## Testing

### Test Scenario 1: New User
1. Create a new account
2. Login and check dashboard
3. Should show "1 Day Streak"

### Test Scenario 2: Consecutive Days
1. Login today
2. Change device date to tomorrow
3. Restart app
4. Streak should increment

### Test Scenario 3: Broken Streak
1. Have a 3+ day streak
2. Change device date to 2+ days later
3. Restart app
4. Streak should reset to 1, but longest_streak preserved

### Test Scenario 4: Same Day Login
1. Login in the morning
2. Close and reopen app
3. Streak should remain the same

## Troubleshooting

### Streak Not Updating
- Check if user is logged in (guest users don't have streaks)
- Verify database migration ran successfully
- Check console for error messages

### Streak Shows 0
- User might be in guest mode
- Database might not have the new columns
- User might not have logged in yet

### Multiple Logins Same Day
- This is expected behavior
- Only the first login of the day counts toward the streak
- Subsequent logins on the same day don't change the streak

## Future Enhancements

Potential improvements:
- 🎖️ Streak milestones (7 days, 30 days, 100 days)
- 📊 Streak history graph
- 🏅 Badges for achieving certain streaks
- 📱 Push notifications to maintain streak
- 🔔 Reminder if user hasn't logged in today
