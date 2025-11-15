import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';

class SupabaseConfig {
  static late final Supabase _instance;
  
  /// Initialize Supabase
  /// Call this in main.dart before runApp()
  static Future<void> initialize() async {
    try {
      _instance = await Supabase.initialize(
        url: AppConstants.supabaseUrl,
        anonKey: AppConstants.supabaseAnonKey,
        debug: kDebugMode, // Enable debug mode in development
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce, // Use PKCE flow for better security
        ),
        realtimeClientOptions: const RealtimeClientOptions(
          logLevel: RealtimeLogLevel.info, // Realtime logging
        ),
      );
      
      if (kDebugMode) {
        print('✅ Supabase initialized successfully');
        print('📍 URL: ${AppConstants.supabaseUrl}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing Supabase: $e');
      }
      rethrow;
    }
  }
  
  /// Get Supabase client instance
  static SupabaseClient get client => _instance.client;
  
  /// Get current user
  static User? get currentUser => client.auth.currentUser;
  
  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;
  
  /// Get user ID
  static String? get userId => currentUser?.id;
  
  /// Get user email
  static String? get userEmail => currentUser?.email;
  
  /// Listen to auth state changes
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  
  /// Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (kDebugMode) {
        print('✅ Sign in successful: ${response.user?.email}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sign in error: $e');
      }
      rethrow;
    }
  }
  
  /// Sign up with email and password
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
      
      if (kDebugMode) {
        print('✅ Sign up successful: ${response.user?.email}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sign up error: $e');
      }
      rethrow;
    }
  }
  
  /// Sign out
  static Future<void> signOut() async {
    try {
      await client.auth.signOut();
      
      if (kDebugMode) {
        print('✅ Sign out successful');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sign out error: $e');
      }
      rethrow;
    }
  }
  
  /// Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await client.auth.resetPasswordForEmail(email);
      
      if (kDebugMode) {
        print('✅ Password reset email sent to: $email');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Reset password error: $e');
      }
      rethrow;
    }
  }
  
  /// Get database reference
  static SupabaseQueryBuilder from(String table) {
    return client.from(table);
  }
  
  /// Get storage reference
  static SupabaseStorageClient get storage => client.storage;
  
  /// Get realtime channel
  static RealtimeChannel channel(String channelName) {
    return client.channel(channelName);
  }
  
  /// Upload file to storage
  static Future<String> uploadFile({
    required String bucket,
    required String path,
    required dynamic file,
    Map<String, String>? fileOptions,
  }) async {
    try {
      final response = await storage.from(bucket).upload(
        path,
        file,
        fileOptions: FileOptions(
          cacheControl: '3600',
          upsert: false,
          contentType: fileOptions?['contentType'],
        ),
      );
      
      // Get public URL
      final url = storage.from(bucket).getPublicUrl(path);
      
      if (kDebugMode) {
        print('✅ File uploaded: $url');
      }
      
      return url;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Upload file error: $e');
      }
      rethrow;
    }
  }
  
  /// Delete file from storage
  static Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await storage.from(bucket).remove([path]);
      
      if (kDebugMode) {
        print('✅ File deleted: $path');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Delete file error: $e');
      }
      rethrow;
    }
  }
  
  /// Check connection to Supabase
  static Future<bool> checkConnection() async {
    try {
      // Try to fetch one row from profiles table
      await client.from(AppConstants.tableProfiles).select().limit(1);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Connection check failed: $e');
      }
      return false;
    }
  }
}

/// Global getter for easy access
SupabaseClient get supabase => SupabaseConfig.client;