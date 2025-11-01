import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class UserProfileService {
  final SupabaseClient _client = SupabaseConfig.client;

  // Get User Profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _client
          .from('user_profiles')
          .select()
          .eq('user_id', userId)
          .single();

      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // Update User Profile
  Future<void> updateUserProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? profileImageUrl,
    double? solarSystemCapacity,
    String? locationCity,
    String? locationAddress,
    bool? emailNotifications,
    bool? pushNotifications,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      final updates = <String, dynamic>{};
      
      if (firstName != null) updates['first_name'] = firstName;
      if (lastName != null) updates['last_name'] = lastName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (profileImageUrl != null) updates['profile_image_url'] = profileImageUrl;
      if (solarSystemCapacity != null) updates['solar_system_capacity'] = solarSystemCapacity;
      if (locationCity != null) updates['location_city'] = locationCity;
      if (locationAddress != null) updates['location_address'] = locationAddress;
      if (emailNotifications != null) updates['email_notifications'] = emailNotifications;
      if (pushNotifications != null) updates['push_notifications'] = pushNotifications;

      await _client
          .from('user_profiles')
          .update(updates)
          .eq('user_id', userId);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Save Educational Insight
  Future<void> saveInsight({
    required String category,
    required String title,
    required String content,
    bool isShared = false,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      // Check if insight with same title already exists
      final existing = await _client
          .from('saved_insights')
          .select()
          .eq('user_id', userId)
          .eq('title', title)
          .maybeSingle();

      if (existing != null) {
        // Update existing insight to mark as shared if needed
        if (isShared && existing['is_shared'] == false) {
          await _client
              .from('saved_insights')
              .update({
                'is_shared': true,
                'shared_at': DateTime.now().toIso8601String(),
              })
              .eq('id', existing['id']);
        }
      } else {
        // Insert new insight
        await _client.from('saved_insights').insert({
          'user_id': userId,
          'category': category,
          'title': title,
          'content': content,
          'is_shared': isShared,
          'shared_at': isShared ? DateTime.now().toIso8601String() : null,
        });
      }
    } catch (e) {
      print('Error saving insight: $e');
      rethrow;
    }
  }

  // Get Saved Insights
  Future<List<Map<String, dynamic>>> getSavedInsights() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('saved_insights')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching saved insights: $e');
      return [];
    }
  }

  // Delete Saved Insight
  Future<void> deleteInsight(String insightId) async {
    try {
      await _client
          .from('saved_insights')
          .delete()
          .eq('id', insightId);
    } catch (e) {
      print('Error deleting insight: $e');
      rethrow;
    }
  }

  // Log User Activity
  Future<void> logActivity({
    required String activityType,
    String? description,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('user_activity_log').insert({
        'user_id': userId,
        'activity_type': activityType,
        'description': description,
      });
    } catch (e) {
      print('Error logging activity: $e');
    }
  }

  // Save Solar Energy Data
  Future<void> saveSolarData({
    required double energyGenerated,
    required double energyConsumed,
    required double costSaved,
    required double co2Saved,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      await _client.from('solar_energy_data').insert({
        'user_id': userId,
        'energy_generated': energyGenerated,
        'energy_consumed': energyConsumed,
        'cost_saved': costSaved,
        'co2_saved': co2Saved,
      });
    } catch (e) {
      print('Error saving solar data: $e');
      rethrow;
    }
  }

  // Get Solar Energy Data
  Future<List<Map<String, dynamic>>> getSolarData({int days = 30}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('solar_energy_data')
          .select()
          .eq('user_id', userId)
          .order('recorded_at', ascending: false)
          .limit(days);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching solar data: $e');
      return [];
    }
  }

  // Update Login Streak
  Future<Map<String, dynamic>> updateLoginStreak() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        return {'current_streak': 0, 'longest_streak': 0};
      }

      // Get user profile with streak data
      final profile = await _client
          .from('user_profiles')
          .select('login_streak, longest_streak, last_login_date, streak_start_date')
          .eq('user_id', userId)
          .single();

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      int currentStreak = profile['login_streak'] ?? 0;
      int longestStreak = profile['longest_streak'] ?? 0;
      String? lastLoginStr = profile['last_login_date'];
      String? streakStartStr = profile['streak_start_date'];
      
      bool isNewStreak = false;
      String? newStreakStartDate = streakStartStr;
      
      if (lastLoginStr != null) {
        final lastLogin = DateTime.parse(lastLoginStr);
        final lastLoginDate = DateTime(lastLogin.year, lastLogin.month, lastLogin.day);
        final daysDifference = today.difference(lastLoginDate).inDays;
        
        if (daysDifference == 0) {
          // Same day login - no change to streak
          return {
            'current_streak': currentStreak,
            'longest_streak': longestStreak,
            'is_new_streak': false,
            'last_login_date': lastLoginStr,
            'streak_start_date': streakStartStr,
          };
        } else if (daysDifference == 1) {
          // Consecutive day - increment streak
          currentStreak += 1;
          isNewStreak = true;
          // Keep existing streak start date
        } else {
          // Streak broken - reset to 1 and set new start date
          currentStreak = 1;
          isNewStreak = true;
          newStreakStartDate = now.toIso8601String();
        }
      } else {
        // First login ever
        currentStreak = 1;
        isNewStreak = true;
        newStreakStartDate = now.toIso8601String();
      }
      
      // Update longest streak if current is higher
      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }
      
      // Update profile with new streak data
      await _client
          .from('user_profiles')
          .update({
            'login_streak': currentStreak,
            'longest_streak': longestStreak,
            'last_login_date': now.toIso8601String(),
            'streak_start_date': newStreakStartDate,
          })
          .eq('user_id', userId);
      
      return {
        'current_streak': currentStreak,
        'longest_streak': longestStreak,
        'is_new_streak': isNewStreak,
        'last_login_date': now.toIso8601String(),
        'streak_start_date': newStreakStartDate,
      };
    } catch (e) {
      print('Error updating login streak: $e');
      return {'current_streak': 0, 'longest_streak': 0};
    }
  }

  // Get Login Streak
  Future<Map<String, dynamic>> getLoginStreak() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        return {
          'current_streak': 0,
          'longest_streak': 0,
          'last_login_date': null,
          'streak_start_date': null,
        };
      }

      final profile = await _client
          .from('user_profiles')
          .select('login_streak, longest_streak, last_login_date, streak_start_date')
          .eq('user_id', userId)
          .single();

      return {
        'current_streak': profile['login_streak'] ?? 0,
        'longest_streak': profile['longest_streak'] ?? 0,
        'last_login_date': profile['last_login_date'],
        'streak_start_date': profile['streak_start_date'],
      };
    } catch (e) {
      print('Error fetching login streak: $e');
      return {
        'current_streak': 0,
        'longest_streak': 0,
        'last_login_date': null,
        'streak_start_date': null,
      };
    }
  }
}
