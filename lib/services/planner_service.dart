import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class PlannerService {
  final SupabaseClient _client = SupabaseConfig.client;

  // Add Task
  Future<void> addTask({
    required String taskName,
    required String applianceType,
    required int powerWatts,
    required double durationHours,
    required DateTime scheduledDate,
    String? scheduledTime,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      await _client.from('planner_tasks').insert({
        'user_id': userId,
        'task_name': taskName,
        'appliance_type': applianceType,
        'power_watts': powerWatts,
        'duration_hours': durationHours,
        'scheduled_date': scheduledDate.toIso8601String().split('T')[0],
        'scheduled_time': scheduledTime,
        'is_completed': false,
      });
    } catch (e) {
      print('Error adding task: $e');
      rethrow;
    }
  }

  // Get Tasks by Date
  Future<List<Map<String, dynamic>>> getTasksByDate(DateTime date) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final dateString = date.toIso8601String().split('T')[0];
      
      final response = await _client
          .from('planner_tasks')
          .select()
          .eq('user_id', userId)
          .eq('scheduled_date', dateString)
          .order('scheduled_time', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching tasks: $e');
      return [];
    }
  }

  // Get All Upcoming Tasks
  Future<List<Map<String, dynamic>>> getUpcomingTasks() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _client
          .from('planner_tasks')
          .select()
          .eq('user_id', userId)
          .gte('scheduled_date', today)
          .order('scheduled_date', ascending: true)
          .order('scheduled_time', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching upcoming tasks: $e');
      return [];
    }
  }

  // Toggle Task Completion
  Future<void> toggleTaskCompletion(int taskId, bool isCompleted) async {
    try {
      await _client
          .from('planner_tasks')
          .update({
            'is_completed': isCompleted,
            'completed_at': isCompleted ? DateTime.now().toIso8601String() : null,
          })
          .eq('id', taskId);
    } catch (e) {
      print('Error toggling task completion: $e');
      rethrow;
    }
  }

  // Delete Task
  Future<void> deleteTask(int taskId) async {
    try {
      await _client
          .from('planner_tasks')
          .delete()
          .eq('id', taskId);
    } catch (e) {
      print('Error deleting task: $e');
      rethrow;
    }
  }

  // Update Task
  Future<void> updateTask({
    required int taskId,
    String? taskName,
    DateTime? scheduledDate,
    String? scheduledTime,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (taskName != null) updates['task_name'] = taskName;
      if (scheduledDate != null) {
        updates['scheduled_date'] = scheduledDate.toIso8601String().split('T')[0];
      }
      if (scheduledTime != null) updates['scheduled_time'] = scheduledTime;

      await _client
          .from('planner_tasks')
          .update(updates)
          .eq('id', taskId);
    } catch (e) {
      print('Error updating task: $e');
      rethrow;
    }
  }
}
