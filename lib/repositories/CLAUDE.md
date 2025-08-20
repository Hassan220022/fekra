# Repositories Layer Documentation

## Purpose
The repositories folder contains the data access layer implementation for the Fekra app. This layer provides an abstraction between the business logic and data persistence, implementing the Repository pattern to centralize data access logic and provide a clean API for data operations.

## Key Components

### 1. **audio_file_repository.dart**
- **Role**: Manages audio file storage and metadata in Supabase
- **Key Features**:
  - Audio file upload/download/deletion from Supabase Storage
  - Audio metadata persistence (file size, duration, MIME type)
  - Signed URL generation for secure audio access
  - Composite operations (upload + save metadata, delete + cleanup)
  - Storage usage tracking and statistics
- **Tables**: `audio_files`
- **Storage Bucket**: `audio-files`

### 2. **category_repository.dart**
- **Role**: Handles category CRUD operations and business logic
- **Key Features**:
  - Category lifecycle management (create, read, update, delete)
  - Default vs custom category separation
  - Real-time category updates via Supabase streams
  - Category usage tracking across ideas
  - Name uniqueness validation
  - Protection against default category deletion
- **Tables**: `categories`
- **Real-time**: Yes (streaming updates)

### 3. **idea_repository.dart**
- **Role**: Manages the core idea entities and related operations
- **Key Features**:
  - Complete idea lifecycle management
  - Pagination support for large datasets
  - Full-text search via database RPC functions
  - Category-based filtering
  - Status-based filtering
  - Real-time updates for ideas and individual idea tracking
  - User statistics aggregation
- **Tables**: `ideas`
- **RPC Functions**: `search_ideas`, `get_ideas_by_category`, `get_user_stats`
- **Real-time**: Yes (streaming updates)

### 4. **settings_repository.dart**
- **Role**: Manages user preferences and account data operations
- **Key Features**:
  - User preferences persistence using JSON storage
  - Complete user data export functionality
  - Storage usage statistics calculation
  - Account deletion with cascading data cleanup
  - Cache management operations
- **Tables**: `user_preferences`, `profiles`, `ideas`, `categories`, `audio_files`

### 5. **index.dart**
- **Role**: Barrel file for convenient repository imports

## Architecture Pattern

### Repository Pattern Implementation
- **Abstract Interfaces**: Each repository defines an abstract base class with the contract
- **Concrete Implementations**: Supabase-specific implementations for all repositories
- **Singleton Pattern**: All repositories use dependency injection through services
- **Error Handling**: Consistent error handling using custom `AppError` types
- **Logging**: Comprehensive logging for all operations using `AppLogger`

### Data Access Strategy
- **Primary Backend**: Supabase (PostgreSQL + Storage)
- **Authentication**: User-scoped data access via Supabase Auth
- **Real-time**: Leverages Supabase real-time subscriptions where applicable
- **Transaction Safety**: Uses database constraints and proper error handling

## Dependencies

### Internal Dependencies
- `../models/`: Data models (Category, Idea, UserPreferences, AudioFileMetadata)
- `../services/supabase_service.dart`: Core Supabase client management
- `../utils/logger.dart`: Centralized logging
- `../utils/app_error.dart`: Custom error types
- `../utils/file_utils.dart`: File utility functions

### External Dependencies
- `supabase_flutter`: Supabase client for Flutter
- `dart:io`: File system operations
- `dart:typed_data`: Binary data handling

## Integration Points

### With Services Layer
- **SupabaseService**: All repositories depend on SupabaseService for client access
- **Authentication**: Repositories respect user authentication state
- **Session Management**: Automatic handling of user sessions

### With Models Layer
- **Entity Serialization**: Uses model `toJson()`/`fromJson()` methods
- **Type Safety**: Strong typing through model classes
- **Data Validation**: Models provide validation logic

### With Business Logic
- **Provider Integration**: Used by state management providers
- **Service Orchestration**: Called by higher-level service classes
- **Error Propagation**: Errors are passed up to business logic layer

## Duplication Check

### ✅ No Significant Duplication Found
- Each repository has distinct responsibilities
- Common patterns (error handling, logging) are abstracted into utilities
- Database operations are specific to each entity type
- CRUD patterns are similar but appropriately specialized

### Shared Patterns (By Design)
- **Error Handling**: Consistent try-catch with AppError wrapping
- **Logging**: Standardized logging patterns across all repositories
- **Supabase Client Access**: Common pattern for accessing Supabase client
- **Authentication Checks**: Similar user authentication validation

## Data Flow Architecture

```
UI Layer (Widgets)
    ↓
State Management (Providers)
    ↓
Services Layer (Business Logic)
    ↓
Repositories Layer (Data Access) ← YOU ARE HERE
    ↓
Supabase Service (Database Client)
    ↓
Supabase Cloud (PostgreSQL + Storage)
```

## Best Practices Implemented

1. **Separation of Concerns**: Each repository handles only its domain
2. **Abstract Interfaces**: Easy to mock for testing and swap implementations
3. **Error Handling**: Consistent error patterns with detailed logging
4. **Real-time Support**: Leverages Supabase streams where beneficial
5. **Type Safety**: Strong typing through model integration
6. **Resource Management**: Proper cleanup and disposal patterns
7. **Security**: User-scoped data access with authentication checks

## Future Considerations

1. **Caching Layer**: Consider adding local caching for frequently accessed data
2. **Offline Support**: Implement local storage fallback for offline scenarios
3. **Batch Operations**: Add bulk operation support for performance
4. **Migration Support**: Consider versioning for data model changes
5. **Analytics**: Add performance metrics and usage tracking