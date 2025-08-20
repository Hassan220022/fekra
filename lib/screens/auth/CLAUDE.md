# Authentication Screens

## Purpose
The authentication screens handle user registration, login, and onboarding for the Fekra app. This module provides a complete authentication flow with multiple sign-in methods and a welcoming first-time user experience.

## User Journey

### Welcome Screen → Sign In/Sign Up Flow
1. **Welcome Screen**: App introduction with branding and OAuth options
2. **Sign In Screen**: Existing user login with email/password
3. **Sign Up Screen**: New user registration with profile creation

### Navigation Flow
```
WelcomeScreen
├── Apple Sign In (OAuth)
├── Google Sign In (OAuth)
├── Continue with Email → SignInScreen
│   ├── Forgot Password (password reset)
│   └── Sign Up Link → SignUpScreen
└── SignUpScreen
    └── Sign In Link → SignInScreen
```

## Key Features

### Welcome Screen (`welcome_screen.dart`)
- **App branding**: Lightbulb icon, app name "Fekra", and tagline
- **Value proposition**: "Transform ideas into reality" with voice-powered description
- **OAuth authentication**: Apple and Google sign-in buttons
- **Voice example**: Demo showing voice input functionality
- **Legal compliance**: Terms and Privacy Policy links

### Sign In Screen (`sign_in_screen.dart`)
- **Email/password form**: Validated input fields with proper keyboard types
- **Password visibility toggle**: Show/hide password functionality
- **Forgot password**: Email-based password reset flow
- **Error handling**: User-friendly error messages and validation
- **Navigation**: Easy switch to sign-up screen

### Sign Up Screen (`sign_up_screen.dart`)
- **Profile creation**: First name, last name, email, and password
- **Password requirements**: Strength validation with helper text
- **User metadata**: Structured data for profile completion
- **Email verification**: Post-registration email confirmation flow
- **Success feedback**: Account creation confirmation

## Dependencies

### State Management
- `AuthProvider`: Handles authentication state and operations
- `Consumer<AuthProvider>`: Reactive UI updates based on auth state

### Services & Utils
- `ErrorHandler`: Centralized error handling and user feedback
- `Validators`: Form validation utilities (email, password, required fields)

### UI Components
- `LoadingOverlay`: Loading states during authentication
- `OAuthButton`: Reusable OAuth provider buttons

## UI Patterns

### Design System
- **Color scheme**: Primary blue with professional gradients
- **Typography**: Clear hierarchy with bold titles and secondary text
- **Spacing**: Consistent padding using `AppConstants`
- **Cards & surfaces**: Elevated containers with subtle shadows

### Form Design
- **Input fields**: Consistent styling with icons and validation
- **Button states**: Loading, disabled, and active states
- **Error feedback**: Inline validation with colored messages
- **Accessibility**: Proper keyboard navigation and focus management

### Visual Elements
- **App icon**: Lightbulb with shadow and branding
- **Voice preview**: Microphone icon with example text
- **Status indicators**: Loading spinners and success/error states

## State Management

### Authentication Flow
```dart
AuthProvider
├── isLoading: bool
├── hasError: bool
├── error: String?
├── user: User?
└── Methods:
    ├── signInWithApple()
    ├── signInWithGoogle()
    ├── signInWithEmailPassword()
    ├── signUpWithEmailPassword()
    ├── resetPassword()
    └── signOut()
```

### Data Flow
1. **Input validation** → Local form state
2. **Authentication attempt** → AuthProvider methods
3. **Loading states** → UI feedback via Consumer
4. **Success/Error** → Navigation or error display
5. **User session** → App-wide authentication state

## Navigation

### Entry Points
- App launch → `WelcomeScreen`
- Deep links → Direct to sign-in
- Session timeout → Return to welcome

### Exit Points
- **Successful auth** → Main app (HomeScreen)
- **OAuth success** → Automatic navigation
- **Email verification** → Pending verification state

### Navigation Patterns
- **Modal presentation**: Overlay-style screen transitions
- **Replace navigation**: Prevent back navigation after successful auth
- **Tab integration**: Auth screens outside main tab structure

## Error Handling

### Validation Errors
- **Email format**: Real-time validation with error display
- **Password strength**: Requirements shown with helper text
- **Required fields**: Immediate feedback on empty fields

### Authentication Errors
- **Invalid credentials**: Clear error messages
- **Network issues**: Retry options and offline handling
- **OAuth failures**: Provider-specific error handling
- **Rate limiting**: Temporary lockout messages

### User Experience
- **Non-blocking errors**: Inline messages without disrupting flow
- **Contextual help**: Links to support and password reset
- **Progress indicators**: Clear feedback during async operations

## Security Considerations

### Data Protection
- **Password handling**: Secure text fields with obscuration
- **Token management**: Automatic secure storage via AuthProvider
- **OAuth security**: Platform-native secure authentication

### Validation
- **Client-side validation**: Immediate feedback for better UX
- **Server-side validation**: Backend verification for security
- **Input sanitization**: Protection against injection attacks

## Performance

### Optimization
- **Lazy loading**: Screens loaded on-demand
- **State persistence**: Auth state survives app restarts
- **Image optimization**: Compressed assets and SVG icons
- **Animation performance**: Smooth transitions with proper disposal

### Memory Management
- **Controller disposal**: Text controllers properly disposed
- **Stream subscriptions**: Auth state listeners managed correctly
- **Image caching**: Profile pictures cached efficiently