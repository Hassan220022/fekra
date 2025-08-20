import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get openAIApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static String get appName => dotenv.env['APP_NAME'] ?? 'Fekra';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static bool get isDebugMode => dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true';
  
  // OAuth Configuration
  static String get googleWebClientId => dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '';
  static String get googleIosClientId => dotenv.env['GOOGLE_IOS_CLIENT_ID'] ?? '';
  static String get appleServiceId => dotenv.env['APPLE_SERVICE_ID'] ?? '';
  
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && 
           supabaseAnonKey.isNotEmpty;
           // Temporarily making OpenAI optional: && openAIApiKey.isNotEmpty;
  }
  
  static bool get isOAuthConfigured {
    return googleWebClientId.isNotEmpty && 
           googleIosClientId.isNotEmpty;
  }
  
  static void validateConfig() {
    if (!isConfigured) {
      throw Exception(
        'Environment configuration is incomplete. Please check your .env file.\n'
        'Required: SUPABASE_URL, SUPABASE_ANON_KEY\n'
        'Optional: OPENAI_API_KEY (needed for AI features)'
      );
    }
  }
  
  static Map<String, String> getConfigSummary() {
    return {
      'Supabase URL': supabaseUrl.isNotEmpty ? '✅ Configured' : '❌ Missing',
      'Supabase Anon Key': supabaseAnonKey.isNotEmpty ? '✅ Configured' : '❌ Missing',
      'OpenAI API Key': openAIApiKey.isNotEmpty ? '✅ Configured' : '❌ Missing',
      'Google OAuth': isOAuthConfigured ? '✅ Configured' : '⚠️ Optional',
      'Apple Service ID': appleServiceId.isNotEmpty ? '✅ Configured' : '⚠️ Optional',
      'Debug Mode': isDebugMode ? '✅ Enabled' : '❌ Disabled',
    };
  }
}