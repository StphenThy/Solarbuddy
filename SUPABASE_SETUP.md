# SolarBuddy - Supabase Integration Setup

## 🔐 Supabase Configuration

Your SolarBuddy app is now connected to Supabase!

### Connection Details
- **Project URL**: `https://xqinapjzstfgqgavnjmu.supabase.co`
- **API Key**: Configured in `lib/config/supabase_config.dart`

## 📋 Database Setup

### 1. Create Tables in Supabase

Go to your Supabase dashboard → SQL Editor and run the schema:

```bash
database/supabase_schema.sql
```

This will create:
- ✅ `user_profiles` - User information and preferences
- ✅ `saved_insights` - Educational content saved by users
- ✅ `user_activity_log` - Track user actions
- ✅ `solar_energy_data` - Solar monitoring data
- ✅ Row Level Security (RLS) policies
- ✅ Automatic triggers for profile creation

### 2. Enable Email Authentication

In Supabase Dashboard:
1. Go to **Authentication** → **Settings**
2. Enable **Email** provider
3. Configure email templates (optional)
4. Set up email confirmations (recommended)

## 🔧 Flutter App Setup

### Services Available

#### 1. **AuthService** (`lib/services/auth_service.dart`)
```dart
import 'package:solarbuddy/services/auth_service.dart';

final authService = AuthService();

// Sign Up
await authService.signUp(
  email: 'user@example.com',
  password: 'password123',
  firstName: 'John',
  lastName: 'Doe',
);

// Sign In
await authService.signIn(
  email: 'user@example.com',
  password: 'password123',
);

// Sign Out
await authService.signOut();

// Reset Password
await authService.resetPassword('user@example.com');
```

#### 2. **UserProfileService** (`lib/services/user_profile_service.dart`)
```dart
import 'package:solarbuddy/services/user_profile_service.dart';

final profileService = UserProfileService();

// Get Profile
final profile = await profileService.getUserProfile();

// Update Profile
await profileService.updateUserProfile(
  firstName: 'John',
  solarSystemCapacity: 5.5,
  locationCity: 'Davao',
);

// Save Insight
await profileService.saveInsight(
  category: 'Maintenance',
  title: 'Clean Panels Monthly',
  content: 'Regular cleaning improves efficiency',
);

// Get Saved Insights
final insights = await profileService.getSavedInsights();

// Save Solar Data
await profileService.saveSolarData(
  energyGenerated: 25.5,
  energyConsumed: 20.0,
  costSaved: 150.0,
  co2Saved: 12.5,
);
```

## 🚀 Testing the Connection

### Quick Test
Run this in your Flutter app to test the connection:

```dart
import 'package:solarbuddy/config/supabase_config.dart';

void testConnection() async {
  print('Supabase URL: ${SupabaseConfig.supabaseUrl}');
  print('Is Connected: ${SupabaseConfig.client != null}');
  print('User Logged In: ${SupabaseConfig.isLoggedIn}');
}
```

## 🔒 Security Features

### Row Level Security (RLS)
All tables have RLS enabled. Users can only:
- ✅ View their own data
- ✅ Update their own data
- ✅ Delete their own data

### Authentication Flow
1. User signs up → Auto-creates profile via trigger
2. Email verification (if enabled)
3. User logs in → Session created
4. JWT token stored securely
5. All API calls authenticated automatically

## 📱 Integration with Existing Screens

### Update AuthScreen
```dart
// In auth_screen.dart
import 'package:solarbuddy/services/auth_service.dart';

final authService = AuthService();

// Sign Up Button
ElevatedButton(
  onPressed: () async {
    try {
      await authService.signUp(
        email: emailController.text,
        password: passwordController.text,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
      );
      // Navigate to dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainNavigation()),
      );
    } catch (e) {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  },
  child: Text('Sign Up'),
);
```

### Update ProfileScreen
```dart
// In profile_screen.dart
import 'package:solarbuddy/services/user_profile_service.dart';

final profileService = UserProfileService();

@override
void initState() {
  super.initState();
  loadProfile();
}

void loadProfile() async {
  final profile = await profileService.getUserProfile();
  if (profile != null) {
    setState(() {
      // Update UI with profile data
      firstName = profile['first_name'];
      solarCapacity = profile['solar_system_capacity'];
    });
  }
}
```

## 🎯 Next Steps

1. **Run the SQL schema** in Supabase dashboard
2. **Test authentication** - Try signing up a test user
3. **Update auth_screen.dart** to use AuthService
4. **Update profile_screen.dart** to use UserProfileService
5. **Test the app** - Sign up, login, save data

## 📚 Documentation

- [Supabase Flutter Docs](https://supabase.com/docs/reference/dart)
- [Authentication Guide](https://supabase.com/docs/guides/auth)
- [Database Guide](https://supabase.com/docs/guides/database)

## 🐛 Troubleshooting

### Connection Issues
- Check if `supabase_flutter` package is installed
- Verify URL and API key in `supabase_config.dart`
- Ensure internet connection is available

### Authentication Errors
- Check if email provider is enabled in Supabase
- Verify password meets requirements (min 6 characters)
- Check Supabase logs in dashboard

### Database Errors
- Verify tables are created (run schema.sql)
- Check RLS policies are enabled
- Verify user has proper permissions

## ✅ Checklist

- [x] Supabase package installed
- [x] Configuration file created
- [x] Auth service created
- [x] Profile service created
- [x] Main.dart initialized
- [ ] Run SQL schema in Supabase
- [ ] Update auth_screen.dart
- [ ] Update profile_screen.dart
- [ ] Test authentication flow
- [ ] Test data storage

---

**Your SolarBuddy app is now ready to use Supabase! 🎉**
