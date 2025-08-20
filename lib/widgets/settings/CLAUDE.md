# Settings Widgets

## Purpose
The settings widgets module provides a comprehensive collection of reusable settings interface components with consistent styling, interaction patterns, and accessibility features for building complex settings screens with various input types and organizational structures.

## Component Architecture

### Core Components
- **SettingsSection**: Container component for organizing related settings with headers and descriptions
- **SettingsToggleTile**: Toggle switch settings with title, subtitle, and icon support
- **SettingsDropdownTile**: Dropdown selection settings with generic type support
- **SettingsSliderTile**: Slider input settings with value formatting and range configuration
- **SettingsNavigationTile**: Navigation settings that link to other screens or dialogs
- **SettingsTextTile**: Text input settings with validation and various input types
- **SettingsDivider**: Visual separator for settings grouping

### Settings Organization System
```
Settings Screen Architecture:
├── SettingsSection[] (grouped settings)
│   ├── Section Header (title, description)
│   ├── Settings Cards (elevated containers)
│   └── Component List (various setting types)
├── SettingsDivider (visual separation)
└── Consistent Theming (AppColors integration)
```

## Reusability

### Universal Settings Components
- **All Tile Types**: Fully reusable across different settings contexts
- **Generic Type Support**: SettingsDropdownTile<T> works with any data type
- **Flexible Configuration**: Extensive customization options for each component
- **Consistent Interface**: Shared prop patterns across all setting components

### Composition Patterns
- **Section Organization**: Group related settings under descriptive headers
- **Mixed Component Types**: Combine different setting types within sections
- **Custom Styling**: Override default theming while maintaining consistency
- **Accessibility Integration**: Built-in accessibility features across all components

## Dependencies

### External Dependencies
- Flutter material design components (ListTile, Switch, Slider, DropdownButton)
- Form validation and input handling systems

### Internal Dependencies
- `AppColors` for consistent color theming throughout settings
- `AppConstants` for spacing, border radius, and layout consistency
- Theme system integration for typography and color adaptation

## UI Patterns

### Visual Design
- **Card-Based Layout**: Elevated cards containing related settings groups
- **Consistent Spacing**: AppConstants spacing for visual rhythm and hierarchy
- **Icon Integration**: Optional leading icons with consistent sizing and coloring
- **State-Based Styling**: Enabled/disabled states with appropriate color changes

### Interaction Patterns
- **Immediate Feedback**: Real-time value changes for sliders and toggles
- **Validation Patterns**: Built-in validation for text inputs with error display
- **Navigation Patterns**: Clear arrow indicators for navigation tiles
- **Progressive Disclosure**: Expandable sections for complex settings

## State Management

### Component State Management
- **Toggle State**: Boolean value management with change callbacks
- **Dropdown State**: Generic value selection with type safety
- **Slider State**: Numeric value management with range constraints and formatting
- **Text State**: String value management with validation and input type handling
- **Navigation State**: Action-based state with callback delegation

### Form Integration
- **Value Binding**: All components support external value binding
- **Change Handling**: Consistent callback patterns for value changes
- **Validation Integration**: Built-in validation for appropriate input types
- **State Persistence**: Integration with app-wide settings persistence

## Composition

### Settings Section Structure
```dart
SettingsSection(
  title: "Section Title",
  description: "Optional section description",
  children: [
    SettingsToggleTile(...),
    SettingsDropdownTile(...),
    SettingsSliderTile(...),
    SettingsDivider(),
    SettingsNavigationTile(...),
  ],
)
```

### Complete Settings Screen Pattern
```dart
Settings Screen Composition:
├── App Bar (title, actions)
├── ScrollView Container
│   ├── SettingsSection (Account)
│   │   ├── Profile Settings
│   │   └── Privacy Settings
│   ├── SettingsSection (Preferences)
│   │   ├── Theme Settings
│   │   ├── Language Settings
│   │   └── Notification Settings
│   ├── SettingsSection (Advanced)
│   │   ├── Debug Options
│   │   └── Developer Settings
│   └── SettingsSection (About)
│       ├── Version Information
│       └── Legal Information
└── Bottom Actions (save, reset)
```

### Component Customization Examples
```dart
// Toggle with custom styling
SettingsToggleTile(
  title: "Enable Notifications",
  subtitle: "Receive push notifications",
  icon: Icons.notifications,
  value: notificationsEnabled,
  onChanged: (value) => updateNotifications(value),
  enabled: true,
)

// Dropdown with generic types
SettingsDropdownTile<AppTheme>(
  title: "App Theme",
  subtitle: "Choose your preferred theme",
  icon: Icons.palette,
  value: currentTheme,
  items: [
    DropdownMenuItem(value: AppTheme.light, child: Text("Light")),
    DropdownMenuItem(value: AppTheme.dark, child: Text("Dark")),
    DropdownMenuItem(value: AppTheme.system, child: Text("System")),
  ],
  onChanged: (theme) => updateTheme(theme),
)

// Slider with custom formatting
SettingsSliderTile(
  title: "Volume",
  subtitle: "Adjust playback volume",
  icon: Icons.volume_up,
  value: currentVolume,
  min: 0.0,
  max: 100.0,
  divisions: 10,
  valueFormatter: (value) => "${value.toInt()}%",
  onChanged: (value) => updateVolume(value),
)

// Text input with validation
SettingsTextTile(
  title: "Display Name",
  subtitle: "Your public display name",
  icon: Icons.person,
  value: currentDisplayName,
  placeholder: "Enter display name",
  onChanged: (value) => updateDisplayName(value),
  keyboardType: TextInputType.text,
)
```

### Accessibility Integration
```dart
Accessibility Features:
├── Semantic Labels (automatic and custom)
├── Keyboard Navigation (tab order, focus)
├── Screen Reader Support (value announcements)
├── Color Contrast (WCAG compliant)
├── Touch Target Sizing (minimum 44x44)
└── State Announcements (value changes)
```

### Theme Integration
```dart
Theme Adaptation:
├── Color Schemes
│   ├── Light Mode Colors
│   ├── Dark Mode Colors
│   └── High Contrast Support
├── Typography
│   ├── Title Styles
│   ├── Subtitle Styles
│   └── Body Text Styles
├── Spacing
│   ├── Consistent Padding
│   ├── Margin Calculations
│   └── Responsive Sizing
└── Animation
    ├── Transition Durations
    ├── Curve Definitions
    └── State Animations
```

### Cross-Component Communication
- **Section Coordination**: Sections manage child component layout and spacing
- **Parent Integration**: All components use callback patterns for external state management
- **Validation Coordination**: Text components integrate with form validation systems
- **Theme Synchronization**: All components automatically adapt to theme changes

### Usage Patterns

#### Basic Settings Screen
```dart
SingleChildScrollView(
  padding: EdgeInsets.all(AppConstants.defaultPadding),
  child: Column([
    SettingsSection(
      title: "General",
      children: [
        SettingsToggleTile(
          title: "Dark Mode",
          value: isDarkMode,
          onChanged: toggleDarkMode,
        ),
        SettingsDropdownTile<Language>(
          title: "Language",
          value: currentLanguage,
          items: languageItems,
          onChanged: updateLanguage,
        ),
      ],
    ),
    SettingsSection(
      title: "Audio",
      children: [
        SettingsSliderTile(
          title: "Master Volume",
          value: masterVolume,
          min: 0.0,
          max: 1.0,
          onChanged: updateMasterVolume,
        ),
      ],
    ),
  ]),
)
```

### Design Philosophy
The settings widgets module embodies the principle of "consistent complexity." While individual components are simple and focused, they can be composed to create sophisticated settings interfaces. The emphasis on accessibility ensures settings are usable by all users, while the comprehensive theming support allows for brand consistency. The generic type support and extensive customization options make these components suitable for any settings context while maintaining visual and behavioral consistency.