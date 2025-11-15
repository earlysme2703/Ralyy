import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../config/constants.dart';
import '../models/diary_entry.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class DiaryProvider extends ChangeNotifier {
  List<DiaryEntry> _entries = [];
  bool _isLoading = false;
  bool _isUploading = false;
  String? _errorMessage;
  RealtimeChannel? _realtimeChannel;

  List<DiaryEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;

  DiaryProvider() {
    _setupRealtimeSubscription();
  }

  /// Setup realtime subscription for live updates
  void _setupRealtimeSubscription() {
    try {
      _realtimeChannel = SupabaseConfig.channel('diary-entries-channel')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: AppConstants.tableDiaryEntries,
          callback: (payload) {
            if (kDebugMode) {
              print('🔔 Realtime update received');
            }
            
            // Refresh entries on any change
            fetchEntries();
          },
        )
        .subscribe();

      if (kDebugMode) {
        print('✅ Realtime subscription active');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error setting up realtime: $e');
      }
    }
  }

  /// Fetch all entries
  Future<void> fetchEntries() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await DatabaseService.fetchDiaryEntries();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load entries';
      _isLoading = false;
      notifyListeners();

      if (kDebugMode) {
        print('Error in fetchEntries: $e');
      }
    }
  }

  /// Create new entry
  Future<bool> createEntry({
    required File imageFile,
    required String note,
    required DateTime entryDate,
    required String userId,
  }) async {
    _isUploading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Upload image first
      final uploadResult = await StorageService.uploadImage(
        imageFile: imageFile,
        userId: userId,
      );

      // Create database entry
      final entry = await DatabaseService.createEntry(
        userId: userId,
        imageUrl: uploadResult['url']!,
        imagePath: uploadResult['path']!,
        note: note,
        entryDate: entryDate,
      );

      // Add to local list (will be updated by realtime too)
      _entries.insert(0, entry);
      _isUploading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = 'Failed to create entry';
      _isUploading = false;
      notifyListeners();

      if (kDebugMode) {
        print('Error in createEntry: $e');
      }

      return false;
    }
  }

  /// Update entry
  Future<bool> updateEntry({
    required String entryId,
    String? note,
    DateTime? entryDate,
  }) async {
    _errorMessage = null;

    try {
      final updatedEntry = await DatabaseService.updateEntry(
        entryId: entryId,
        note: note,
        entryDate: entryDate,
      );

      // Update local list
      final index = _entries.indexWhere((e) => e.id == entryId);
      if (index != -1) {
        _entries[index] = updatedEntry;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = 'Failed to update entry';
      notifyListeners();

      if (kDebugMode) {
        print('Error in updateEntry: $e');
      }

      return false;
    }
  }

  /// Delete entry (with image)
  Future<bool> deleteEntry(String entryId, String imagePath) async {
    _errorMessage = null;

    try {
      // Delete from database
      await DatabaseService.deleteEntry(entryId);

      // Delete image from storage
      await StorageService.deleteImage(imagePath);

      // Remove from local list
      _entries.removeWhere((e) => e.id == entryId);
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete entry';
      notifyListeners();

      if (kDebugMode) {
        print('Error in deleteEntry: $e');
      }

      return false;
    }
  }

  /// Search entries
  Future<void> searchEntries(String keyword) async {
    if (keyword.isEmpty) {
      fetchEntries();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await DatabaseService.searchEntries(keyword);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to search entries';
      _isLoading = false;
      notifyListeners();

      if (kDebugMode) {
        print('Error in searchEntries: $e');
      }
    }
  }

  /// Get entries grouped by date
  Map<String, List<DiaryEntry>> get entriesGroupedByDate {
    final grouped = <String, List<DiaryEntry>>{};

    for (final entry in _entries) {
      final dateKey = _formatDateKey(entry.entryDate);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(entry);
    }

    return grouped;
  }

  String _formatDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final entryDate = DateTime(date.year, date.month, date.day);

    if (entryDate == today) {
      return 'Today';
    } else if (entryDate == yesterday) {
      return 'Yesterday';
    } else {
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtimeChannel?.unsubscribe();
    super.dispose();
  }
}