import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'constants/app_theme.dart';
import 'constants/app_constants.dart';
import 'utils/logger.dart';
import 'utils/env_config.dart';
import 'services/supabase_service.dart';
import 'services/auth_service.dart';
import 'services/session_service.dart';
import 'services/openai_service.dart';
import 'providers/auth_provider.dart';
import 'providers/ideas_provider.dart';
import 'providers/categories_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/idea_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/settings_repository.dart';
import 'widgets/auth/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize logger
  AppLogger.init();
  AppLogger.info('Starting Fekra app...');
  
  try {
    // Load environment variables
    await dotenv.load(fileName: ".env");
    AppLogger.info('Environment variables loaded');
    
    // Validate configuration
    EnvConfig.validateConfig();
    AppLogger.info('Configuration validated successfully');
    
    // Initialize Supabase
    await SupabaseService.initialize();
    
    // Initialize Session Service
    await SessionService.instance.initialize();
    
    // Initialize OpenAI Service
    OpenAIService.instance.initialize();
    
    // Run comprehensive backend validation in debug mode
    if (kDebugMode) {
      // Temporarily disabled to allow app to start while fixing backend issues
      AppLogger.info('Backend validation temporarily disabled for development');
      // TODO: Re-enable after fixing OpenAI API key, storage bucket, and RLS policies
      /*
      final validationResult = await BackendValidationRunner.runFullValidation();
      BackendValidationRunner.printValidationReport(validationResult);
      
      if (!validationResult.isReadyForDevelopment) {
        AppLogger.error('⚠️ Backend validation failed. Please fix issues before proceeding.');
      } else {
        AppLogger.info('🚀 Backend is ready for development!');
      }
      */
    }
    
    runApp(const FekraApp());
  } catch (e, stackTrace) {
    AppLogger.error('Failed to initialize app', e, stackTrace);
    runApp(const ErrorApp());
  }
}

class FekraApp extends StatelessWidget {
  const FekraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthServiceImpl(),
        ),
        Provider<IdeaRepository>(
          create: (_) => SupabaseIdeaRepository(),
        ),
        Provider<CategoryRepository>(
          create: (_) => SupabaseCategoryRepository(),
        ),
        Provider<SettingsRepository>(
          create: (_) => SupabaseSettingsRepository(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            context.read<AuthService>(),
          ),
        ),
        ChangeNotifierProvider<IdeasProvider>(
          create: (context) => IdeasProvider(
            context.read<IdeaRepository>(),
          ),
        ),
        ChangeNotifierProvider<CategoriesProvider>(
          create: (context) => CategoriesProvider(
            context.read<CategoryRepository>(),
          ),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (context) => SettingsProvider(
            context.read<SettingsRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Transform ideas into reality',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 48),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Configuration Error',
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Configuration Error',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Please check your .env file and ensure all required environment variables are set.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Restart the app
                    main();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}