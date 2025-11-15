import 'package:flutter/foundation.dart';
import '../config/supabase_config.dart';
import '../config/constants.dart';
import '../models/diary_entry.dart';
import '../models/user_profile.dart';

class DatabaseService {
  /// Fetch all diary entries (couple's entries)
  static Future<List<DiaryEntry>> fetchDiaryEntries() async {
    try {
      if (kDebugMode) {
        print('📥 Fetching diary entries...');
      }

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .select('*, profiles!inner(display_name, avatar_color)')
          .order('entry_date', ascending: false)
          .order('created_at', ascending: false);

      final entries = (response as List)
          .map((json) => DiaryEntry.fromJson(json))
          .toList();

      if (kDebugMode) {
        print('✅ Fetched ${entries.length} entries');
      }

      return entries;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching entries: $e');
      }
      rethrow;
    }
  }

  /// Fetch entries by user ID
  static Future<List<DiaryEntry>> fetchEntriesByUser(String userId) async {
    try {
      if (kDebugMode) {
        print('📥 Fetching entries for user: $userId');
      }

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .select('*, profiles!inner(display_name, avatar_color)')
          .eq('user_id', userId)
          .order('entry_date', ascending: false);

      final entries = (response as List)
          .map((json) => DiaryEntry.fromJson(json))
          .toList();

      if (kDebugMode) {
        print('✅ Fetched ${entries.length} entries for user');
      }

      return entries;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching user entries: $e');
      }
      rethrow;
    }
  }

  /// Create new diary entry
  static Future<DiaryEntry> createEntry({
    required String userId,
    required String imageUrl,
    required String imagePath,
    required String note,
    required DateTime entryDate,
  }) async {
    try {
      if (kDebugMode) {
        print('📝 Creating new entry...');
      }

      final data = {
        'user_id': userId,
        'image_url': imageUrl,
        'image_path': imagePath,
        'note': note,
        'entry_date': entryDate.toIso8601String().split('T')[0],
      };

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .insert(data)
          .select('*, profiles!inner(display_name, avatar_color)')
          .single();

      final entry = DiaryEntry.fromJson(response);

      if (kDebugMode) {
        print('✅ Entry created: ${entry.id}');
      }

      return entry;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error creating entry: $e');
      }
      rethrow;
    }
  }

  /// Update diary entry
  static Future<DiaryEntry> updateEntry({
    required String entryId,
    String? note,
    DateTime? entryDate,
  }) async {
    try {
      if (kDebugMode) {
        print('✏️ Updating entry: $entryId');
      }

      final updates = <String, dynamic>{};
      if (note != null) updates['note'] = note;
      if (entryDate != null) {
        updates['entry_date'] = entryDate.toIso8601String().split('T')[0];
      }

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .update(updates)
          .eq('id', entryId)
          .select('*, profiles!inner(display_name, avatar_color)')
          .single();

      final entry = DiaryEntry.fromJson(response);

      if (kDebugMode) {
        print('✅ Entry updated successfully');
      }

      return entry;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating entry: $e');
      }
      rethrow;
    }
  }

  /// Delete diary entry
  static Future<void> deleteEntry(String entryId) async {
    try {
      if (kDebugMode) {
        print('🗑️ Deleting entry: $entryId');
      }

      await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .delete()
          .eq('id', entryId);

      if (kDebugMode) {
        print('✅ Entry deleted successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting entry: $e');
      }
      rethrow;
    }
  }

  /// Get single entry by ID
  static Future<DiaryEntry> getEntryById(String entryId) async {
    try {
      if (kDebugMode) {
        print('📥 Fetching entry: $entryId');
      }

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .select('*, profiles!inner(display_name, avatar_color)')
          .eq('id', entryId)
          .single();

      final entry = DiaryEntry.fromJson(response);

      if (kDebugMode) {
        print('✅ Entry fetched successfully');
      }

      return entry;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching entry: $e');
      }
      rethrow;
    }
  }

  /// Get user profile by ID
  static Future<UserProfile> getUserProfile(String userId) async {
    try {
      if (kDebugMode) {
        print('📥 Fetching user profile: $userId');
      }

      final response = await SupabaseConfig.from(AppConstants.tableProfiles)
          .select()
          .eq('id', userId)
          .single();

      final profile = UserProfile.fromJson(response);

      if (kDebugMode) {
        print('✅ Profile fetched: ${profile.displayName}');
      }

      return profile;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching profile: $e');
      }
      rethrow;
    }
  }

  /// Get partner profile
  static Future<UserProfile?> getPartnerProfile(String currentUserId) async {
    try {
      if (kDebugMode) {
        print('📥 Fetching partner profile...');
      }

      // Get current user's profile first
      final currentProfile = await getUserProfile(currentUserId);

      if (currentProfile.partnerId == null) {
        if (kDebugMode) {
          print('ℹ️ No partner linked');
        }
        return null;
      }

      // Get partner's profile
      final partnerProfile = await getUserProfile(currentProfile.partnerId!);

      if (kDebugMode) {
        print('✅ Partner profile fetched: ${partnerProfile.displayName}');
      }

      return partnerProfile;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching partner profile: $e');
      }
      return null;
    }
  }

  /// Search entries by keyword
  static Future<List<DiaryEntry>> searchEntries(String keyword) async {
    try {
      if (kDebugMode) {
        print('🔍 Searching entries: $keyword');
      }

      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .select('*, profiles!inner(display_name, avatar_color)')
          .ilike('note', '%$keyword%')
          .order('entry_date', ascending: false);

      final entries = (response as List)
          .map((json) => DiaryEntry.fromJson(json))
          .toList();

      if (kDebugMode) {
        print('✅ Found ${entries.length} entries');
      }

      return entries;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error searching entries: $e');
      }
      rethrow;
    }
  }

  /// Get entries count by user
  static Future<int> getEntriesCount(String userId) async {
    try {
      final response = await SupabaseConfig.from(AppConstants.tableDiaryEntries)
          .select()
          .eq('user_id', userId)
          .count();

      return response.count;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting entries count: $e');
      }
      return 0;
    }
  }
}