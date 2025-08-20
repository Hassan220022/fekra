# Auth Widgets

## Purpose
The auth widgets module provides authentication-related UI components for handling user authentication flows, OAuth integrations, and authentication state management throughout the application.

## Component Architecture

### Core Components
- **AuthWrapper**: Master authentication controller widget that determines which screen to display based on authentication state
- **OAuthButton**: Reusable OAuth authentication button with provider-specific styling and loading states
- **AuthLoadingScreen**: Branded loading screen shown during authentication state determination

### Widget Hierarchy
```
AuthWrapper (Consumer<AuthProvider>)
├── AuthLoadingScreen (Loading state)
├── WelcomeScreen (Unauthenticated)
└── HomeScreen (Authenticated)
```

## Reusability

### High Reusability Components
- **OAuthButton**: Supports multiple OAuth providers (Apple, Google) with dynamic styling
- **AuthLoadingScreen**: Generic branded loading screen reusable across app initialization

### Configuration Options
- **OAuthButton**: Provider type, loading state, callback handlers, size customization
- **AuthWrapper**: Automatic state-based navigation with no configuration needed

## Dependencies

### External Dependencies
- `provider` package for state management integration
- `AuthProvider` for authentication state and methods

### Internal Dependencies
- `WelcomeScreen` and `HomeScreen` for navigation targets
- `AppColors` and `AppConstants` for consistent theming
- `OAuthProvider` enum for provider type definitions

## UI Patterns

### Visual Design
- Gradient-based button styling with provider-specific colors
- Consistent brand presentation with app logo and tagline
- Smooth loading animations with circular progress indicators
- Provider-specific iconography (Apple, Google icons)

### Interaction Patterns
- Tap-to-authenticate with visual feedback
- Loading state management with disabled interactions
- Automatic state-based navigation
- Error state handling through parent providers

## State Management

### AuthWrapper State Management
- **Consumer Pattern**: Listens to AuthProvider changes
- **Reactive Navigation**: Automatically switches screens based on authentication status
- **Loading Handling**: Shows loading screen during initial state determination

### OAuthButton State Management
- **Loading State**: Manages button disabled state during authentication
- **Provider State**: Switches styling based on OAuth provider type
- **Event Handling**: Delegates authentication actions to parent components

## Composition

### Authentication Flow Integration
```dart
AuthWrapper() // Root authentication controller
├── AuthProvider.listen() // State management
├── AuthLoadingScreen() // Loading state
├── WelcomeScreen() 
│   └── OAuthButton() // Authentication triggers
└── HomeScreen() // Authenticated content
```

### Usage Patterns
- **AuthWrapper** as app root to handle global authentication state
- **OAuthButton** in login/welcome screens with provider-specific configuration
- **AuthLoadingScreen** during app initialization and authentication transitions

### Cross-Component Communication
- AuthWrapper consumes AuthProvider state changes
- OAuthButton triggers authentication through callback props
- Seamless navigation between authenticated and unauthenticated states
- Loading states coordinated through provider pattern

### Design Philosophy
The auth widgets follow a separation of concerns approach where UI components handle presentation while business logic remains in providers. This enables clean testing, reusable components, and consistent authentication experiences across the application.