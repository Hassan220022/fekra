# Constants Folder

## Purpose
The `constants/` folder serves as the centralized configuration hub for the Fekra Flutter application, providing a single source of truth for design tokens, application-wide constants, and theme configuration. This folder follows the **Constants Pattern** to ensure consistency across the entire application.

## Key Components

### 1. **app_colors.dart**
**Role**: Color system and design tokens
- **Primary Colors**: Brand colors (primary, primaryDark, accent)
- **Surface Colors**: Background and surface definitions
- **Status Colors**: Success, error, warning, info states
- **Text Colors**: Semantic text color hierarchy
- **Interactive Colors**: Hover, pressed, and disabled states
- **Border Colors**: Consistent border and divider styling

### 2. **app_constants.dart**
**Role**: Application-wide constants and configuration
- **Padding/Margin Values**: Consistent spacing system
- **Animation Durations**: Standard timing for transitions
- **API Configuration**: Base URLs and endpoints
- **File Size Limits**: Upload and processing constraints
- **UI Dimensions**: Standard component sizes
- **App Metadata**: Name, version, and branding constants

### 3. **app_theme.dart**
**Role**: Material Design 3 theme configuration
- **ThemeData Definition**: Complete Material theme setup
- **Typography System**: Text styles and font scales
- **Component Themes**: Button, card, and input field styling
- **Color Scheme Mapping**: Semantic color assignments
- **Dark/Light Mode**: Theme variants and switching logic

### 4. **index.dart**
**Role**: Export barrel for clean imports
- Centralized export point for all constants
- Simplifies import statements throughout the app
- Provides namespace organization

## Architecture Pattern

### Constants Pattern Implementation
```dart
// Clean imports from anywhere in the app
import '../constants/index.dart';

// Usage with semantic naming
Container(
  color: AppColors.primary,
  padding: EdgeInsets.all(AppConstants.defaultPadding),
)
```

### Design System Foundation
The constants folder establishes the foundation layer of the design system:
- **No Dependencies**: This folder has zero external dependencies
- **Widely Consumed**: Used by widgets, screens, and other UI components
- **Immutable Values**: All constants are compile-time constants
- **Semantic Naming**: Values have meaningful, descriptive names

## Dependencies
- **Upstream**: None (foundation layer)
- **Downstream**: Used by widgets, screens, themes, and all UI components
- **External**: Flutter Material Design library

## Duplication Check
✅ **No Duplication Found**
- Colors are defined once and reused consistently
- Constants follow single source of truth principle
- Theme configuration is centralized without redundancy
- Proper namespacing prevents naming conflicts

## Usage Examples

### Color Usage
```dart
// Consistent color usage across components
Container(
  decoration: BoxDecoration(
    color: AppColors.surface,
    border: Border.all(color: AppColors.border),
  ),
  child: Text(
    'Content',
    style: TextStyle(color: AppColors.textPrimary),
  ),
)
```

### Constants Usage
```dart
// Consistent spacing and sizing
Padding(
  padding: EdgeInsets.all(AppConstants.defaultPadding),
  child: SizedBox(
    height: AppConstants.buttonHeight,
    child: ElevatedButton(/* ... */),
  ),
)
```

### Theme Usage
```dart
// Theme integration in MaterialApp
MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  // ... app configuration
)
```

## Best Practices
1. **Always use semantic constants** instead of hardcoded values
2. **Follow the naming convention** (AppColors.*, AppConstants.*)
3. **Add new constants here** rather than creating ad-hoc values
4. **Maintain consistency** with the established design system
5. **Document any new constants** with clear purpose and usage examples

## Impact on Architecture
The constants folder enables:
- **Consistent Visual Design**: Unified look and feel
- **Easy Theme Switching**: Centralized theme management
- **Maintainable Code**: Single point of change for design updates
- **Developer Productivity**: Semantic names improve code readability
- **Design System Compliance**: Enforces design standards across teams